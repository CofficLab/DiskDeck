import Foundation

/// 卷页视图模型：已挂载卷清单，可见期间每 10 秒自动刷新。
@MainActor
final class DiskVolumesViewModel: ObservableObject {
    @Published private(set) var volumes: [VolumeSnapshot] = []
    @Published private(set) var lastUpdated: Date?
    @Published private(set) var hasLoaded = false

    private var timer: Timer?

    func start() {
        guard timer == nil else { return }
        reload()
        timer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.reload()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func reload() {
        volumes = DiskInfoService.loadVolumes()
        lastUpdated = Date()
        hasLoaded = true
    }
}
