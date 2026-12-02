import Foundation

/// 全盘 I/O 计数的差分累加器：总览与实时 I/O 两个视图模型共用。
///
/// 每秒调用一次 `sample()`，把 `DiskIOReader` 的累计计数器换算成
/// 瞬时速率与最近 60 点历史。计数器可能因设备上下线而回退，
/// 回退时按 0 处理，避免出现巨大负值。
@MainActor
final class DiskIOAccumulator {
    static let historyLength = 60

    private(set) var readBytesPerSecond: Double = 0
    private(set) var writeBytesPerSecond: Double = 0
    private(set) var readIOPS: Double = 0
    private(set) var writeIOPS: Double = 0
    private(set) var readHistory: [Double] = Array(repeating: 0, count: historyLength)
    private(set) var writeHistory: [Double] = Array(repeating: 0, count: historyLength)

    private var lastCounters: DiskIOReader.Counters?
    private var lastSampleTime: Date?

    var isActive: Bool {
        readBytesPerSecond + writeBytesPerSecond > 0
    }

    func sample() {
        guard let counters = DiskIOReader.currentCounters() else { return }
        let now = Date()
        defer {
            lastCounters = counters
            lastSampleTime = now
        }

        guard let previous = lastCounters, let previousTime = lastSampleTime else { return }
        let interval = now.timeIntervalSince(previousTime)
        guard interval > 0 else { return }

        let readBytes = delta(counters.readBytes, previous.readBytes)
        let writeBytes = delta(counters.writeBytes, previous.writeBytes)
        let readOps = delta(counters.readOperations, previous.readOperations)
        let writeOps = delta(counters.writeOperations, previous.writeOperations)

        readBytesPerSecond = Double(readBytes) / interval
        writeBytesPerSecond = Double(writeBytes) / interval
        readIOPS = Double(readOps) / interval
        writeIOPS = Double(writeOps) / interval
        readHistory = Self.append(readBytesPerSecond, to: readHistory)
        writeHistory = Self.append(writeBytesPerSecond, to: writeHistory)
    }

    func reset() {
        lastCounters = nil
        lastSampleTime = nil
    }

    private func delta(_ current: UInt64, _ previous: UInt64) -> UInt64 {
        current >= previous ? current - previous : 0
    }

    private static func append(_ value: Double, to history: [Double]) -> [Double] {
        Array((history + [value]).suffix(historyLength))
    }
}
