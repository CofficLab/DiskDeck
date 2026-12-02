import Foundation

@MainActor
final class DiskSpeedTestViewModel: ObservableObject {
    enum Phase: Equatable {
        case idle
        case preparing
        case writing
        case reading
        case finished
    }

    @Published var selectedTargetID: String?
    @Published private(set) var targets: [DiskSpeedTarget] = []
    @Published private(set) var isRunning = false
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var progress: Double = 0
    @Published private(set) var passNumber = 0
    @Published private(set) var liveWriteBytesPerSecond: Double = 0
    @Published private(set) var liveReadBytesPerSecond: Double = 0
    @Published private(set) var result: DiskSpeedResult?
    @Published private(set) var errorMessage: String?
    @Published private(set) var cancellationMessage: String?
    @Published private(set) var history: [DiskSpeedResult] = []

    private var task: Task<Void, Never>?

    /// 由宿主插件注入；nil 时不持久化（Lumi 的组合视图不落盘）。
    var historyStore: DiskSpeedHistoryStore?

    var selectedTarget: DiskSpeedTarget? {
        targets.first { $0.id == selectedTargetID } ?? targets.first
    }

    /// 重新扫描已挂载卷并刷新测试目标；视图出现时调用。
    func refreshTargets() {
        syncTargets(from: DiskInfoService.loadVolumes())
    }

    /// 卷清单变化时重建目标列表，尽量保留当前选择。
    func syncTargets(from volumes: [VolumeSnapshot]) {
        var next: [DiskSpeedTarget] = []
        let temporaryLabel = DiskInfoLocalization.string("Temporary folder")
        if let root = volumes.first(where: { $0.isRoot }) {
            next.append(DiskSpeedTarget(
                id: "system-temp",
                name: "\(root.name) · \(temporaryLabel)",
                directory: FileManager.default.temporaryDirectory
            ))
        } else {
            next.append(DiskSpeedTarget(
                id: "system-temp",
                name: temporaryLabel,
                directory: FileManager.default.temporaryDirectory
            ))
        }

        for volume in volumes where !volume.isRoot && !volume.isReadOnly && volume.isLocal {
            next.append(DiskSpeedTarget(
                id: volume.id,
                name: volume.name,
                directory: URL(fileURLWithPath: volume.mountPath)
            ))
        }

        targets = next
        if selectedTargetID == nil || !next.contains(where: { $0.id == selectedTargetID }) {
            selectedTargetID = next.first?.id
        }
    }

    func start() {
        guard !isRunning, let target = selectedTarget else { return }

        isRunning = true
        phase = .preparing
        progress = 0
        passNumber = 0
        liveWriteBytesPerSecond = 0
        liveReadBytesPerSecond = 0
        result = nil
        errorMessage = nil
        cancellationMessage = nil

        task = Task { [weak self] in
            guard let self else { return }
            do {
                let next = try await DiskSpeedTester.run(target: target) { [weak self] update in
                    await MainActor.run {
                        self?.apply(update)
                    }
                }
                result = next
                liveWriteBytesPerSecond = next.writeBytesPerSecond
                liveReadBytesPerSecond = next.readBytesPerSecond
                phase = .finished
                if let historyStore {
                    historyStore.append(next)
                    history = historyStore.load()
                }
            } catch is CancellationError {
                phase = .idle
                cancellationMessage = DiskInfoLocalization.string("The speed test was cancelled.")
            } catch {
                phase = .idle
                errorMessage = error.localizedDescription
            }
            isRunning = false
            task = nil
        }
    }

    func cancel() {
        task?.cancel()
    }

    func loadHistory() {
        guard let historyStore else { return }
        history = historyStore.load()
    }

    func clearHistory() {
        historyStore?.clear()
        history = []
    }

    private func apply(_ update: DiskSpeedProgress) {
        progress = min(1, max(0, update.fraction))
        passNumber = update.pass

        switch update.phase {
        case .preparing:
            phase = .preparing
        case .writing:
            phase = .writing
            liveWriteBytesPerSecond = update.bytesPerSecond
        case .reading:
            phase = .reading
            liveReadBytesPerSecond = update.bytesPerSecond
        }
    }
}
