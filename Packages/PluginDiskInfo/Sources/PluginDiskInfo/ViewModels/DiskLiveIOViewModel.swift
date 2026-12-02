import Foundation

/// 实时 I/O 页视图模型：全盘读写吞吐与 IOPS，每秒采样一次。
@MainActor
final class DiskLiveIOViewModel: ObservableObject {
    @Published private(set) var readBytesPerSecond: Double = 0
    @Published private(set) var writeBytesPerSecond: Double = 0
    @Published private(set) var readIOPS: Double = 0
    @Published private(set) var writeIOPS: Double = 0
    @Published private(set) var readHistory: [Double] = Array(
        repeating: 0,
        count: DiskIOAccumulator.historyLength
    )
    @Published private(set) var writeHistory: [Double] = Array(
        repeating: 0,
        count: DiskIOAccumulator.historyLength
    )

    private let io = DiskIOAccumulator()
    private var timer: Timer?

    var isActive: Bool { io.isActive }

    func start() {
        guard timer == nil else { return }
        sampleIO()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.sampleIO()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        io.reset()
    }

    func refreshNow() {
        sampleIO()
    }

    private func sampleIO() {
        io.sample()
        readBytesPerSecond = io.readBytesPerSecond
        writeBytesPerSecond = io.writeBytesPerSecond
        readIOPS = io.readIOPS
        writeIOPS = io.writeIOPS
        readHistory = io.readHistory
        writeHistory = io.writeHistory
    }
}
