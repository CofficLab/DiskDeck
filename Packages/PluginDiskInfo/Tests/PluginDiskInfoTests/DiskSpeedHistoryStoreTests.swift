import Foundation
import Testing
@testable import PluginDiskInfo

@MainActor
@Suite("DiskSpeedHistoryStore")
struct DiskSpeedHistoryStoreTests {
    private func makeStore() -> (DiskSpeedHistoryStore, URL) {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("diskdeck-history-tests-\(UUID().uuidString).json")
        return (DiskSpeedHistoryStore(fileURL: url), url)
    }

    private func makeResult(write: Double = 3_000_000_000, read: Double = 5_000_000_000) -> DiskSpeedResult {
        DiskSpeedResult(
            targetName: "Macintosh HD",
            targetPath: "/",
            fileBytes: 512 * 1024 * 1024,
            writePasses: 3,
            readPasses: 3,
            writeBytesPerSecond: write,
            readBytesPerSecond: read,
            writeDuration: 1.5,
            readDuration: 1.0,
            completedAt: Date(timeIntervalSince1970: 1_800_000_000)
        )
    }

    @Test("missing file loads as empty")
    func missingFile() {
        let (store, _) = makeStore()
        #expect(store.load().isEmpty)
    }

    @Test("append then load round-trips newest first")
    func roundTrip() throws {
        let (store, _) = makeStore()
        let first = makeResult(write: 1)
        let second = makeResult(write: 2)
        store.append(first)
        store.append(second)

        let history = store.load()
        #expect(history.count == 2)
        #expect(history.first?.writeBytesPerSecond == 2)
        #expect(history.last?.writeBytesPerSecond == 1)
        #expect(history.first?.targetName == "Macintosh HD")
    }

    @Test("history is capped at 50 records")
    func cap() {
        let (store, _) = makeStore()
        for index in 0..<60 {
            store.append(makeResult(write: Double(index)))
        }
        let history = store.load()
        #expect(history.count == DiskSpeedHistoryStore.maxRecords)
        #expect(history.first?.writeBytesPerSecond == 59)
    }

    @Test("clear removes the file")
    func clear() {
        let (store, url) = makeStore()
        store.append(makeResult())
        #expect(FileManager.default.fileExists(atPath: url.path))

        store.clear()
        #expect(!FileManager.default.fileExists(atPath: url.path))
        #expect(store.load().isEmpty)
    }

    @Test("corrupted file loads as empty instead of crashing")
    func corruptedFile() throws {
        let (store, url) = makeStore()
        try Data("not json".utf8).write(to: url)

        #expect(store.load().isEmpty)
    }
}
