import Foundation

/// 总览页视图模型：卷清单、物理磁盘、实时 I/O 与最近一次测速。
///
/// 与测速插件共享同一个历史文件（各自持有独立 store 实例，读盘即刷新），
/// 插件之间互不引用。
@MainActor
final class DiskOverviewViewModel: ObservableObject {
    @Published private(set) var volumes: [VolumeSnapshot] = []
    @Published private(set) var physicalDisks: [PhysicalDisk] = []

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

    @Published private(set) var lastSpeedResult: DiskSpeedResult?
    @Published private(set) var lastUpdated: Date?
    @Published private(set) var hasLoaded = false

    private let historyStore: DiskSpeedHistoryStore?
    private let io = DiskIOAccumulator()
    private var ioTimer: Timer?
    private var inventoryTimer: Timer?

    init(historyStore: DiskSpeedHistoryStore? = nil) {
        self.historyStore = historyStore
    }

    // MARK: - Aggregates

    var totalCapacity: Int64 { volumes.reduce(0) { $0 + $1.total } }
    var usedCapacity: Int64 { volumes.reduce(0) { $0 + $1.used } }
    var availableCapacity: Int64 { volumes.reduce(0) { $0 + $1.available } }
    var usageFraction: Double {
        totalCapacity > 0 ? Double(usedCapacity) / Double(totalCapacity) : 0
    }

    var isActive: Bool { io.isActive }

    // MARK: - Lifecycle

    func start() {
        guard ioTimer == nil else { return }

        reloadInventory()
        sampleIO()

        ioTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.sampleIO()
            }
        }
        inventoryTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.reloadInventory()
            }
        }
    }

    func stop() {
        ioTimer?.invalidate()
        ioTimer = nil
        inventoryTimer?.invalidate()
        inventoryTimer = nil
        io.reset()
    }

    // MARK: - Data

    func reloadInventory() {
        volumes = DiskInfoService.loadVolumes()
        physicalDisks = DiskInfoService.loadPhysicalDisks()
        lastSpeedResult = historyStore?.load().first
        lastUpdated = Date()
        hasLoaded = true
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
