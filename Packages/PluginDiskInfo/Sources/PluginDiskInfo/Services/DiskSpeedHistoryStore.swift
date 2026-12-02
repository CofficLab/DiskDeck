import Foundation

/// 测速历史的本地持久化（JSON 文件，封顶 50 条）。
///
/// 测速插件写入、总览插件读取：两个插件各持一个指向同一文件的实例，
/// 互不引用对方，只通过文件共享数据。每次读取都重新读盘，文件很小，
/// 换取两个实例之间零同步逻辑。
@MainActor
final class DiskSpeedHistoryStore {
    static let maxRecords = 50

    private let fileURL: URL

    /// 以宿主应用名作为 Application Support 下的目录名；拿不到目录时返回 nil。
    init?(directoryName: String) {
        guard let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else { return nil }
        fileURL = base
            .appendingPathComponent(directoryName, isDirectory: true)
            .appendingPathComponent("speed-history.json")
    }

    /// 供测试注入临时文件位置。
    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    func load() -> [DiskSpeedResult] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([DiskSpeedResult].self, from: data)) ?? []
    }

    func append(_ result: DiskSpeedResult) {
        var records = load()
        records.insert(result, at: 0)
        if records.count > Self.maxRecords {
            records = Array(records.prefix(Self.maxRecords))
        }
        save(records)
    }

    func clear() {
        try? FileManager.default.removeItem(at: fileURL)
    }

    private func save(_ records: [DiskSpeedResult]) {
        guard let data = try? JSONEncoder().encode(records) else { return }
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try data.write(to: fileURL, options: .atomic)
        } catch {
            // 磁盘不可用时丢弃本次写入，不打断测速流程。
        }
    }
}
