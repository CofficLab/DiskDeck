import KernelCore
import Testing
@testable import PluginDiskInfo

@Suite("DiskEntryPluginConfiguration presets")
struct DiskEntryPluginConfigurationTests {
    private let presets: [DiskEntryPluginConfiguration] = [
        .overview, .volumes, .liveIO, .speedTest, .hardware,
    ]

    @Test("plugin IDs are unique")
    func uniqueIDs() {
        let ids = presets.map(\.pluginID)
        #expect(Set(ids).count == ids.count)
    }

    @Test("orders are unique")
    func uniqueOrders() {
        let orders = presets.map(\.order)
        #expect(Set(orders).count == orders.count)
    }

    @Test("system images are unique")
    func uniqueSystemImages() {
        let images = presets.map(\.systemImage)
        #expect(Set(images).count == images.count)
    }

    @Test("only the overview entry activates on boot")
    func autoActivation() {
        #expect(DiskEntryPluginConfiguration.overview.autoActivatesOnBoot)
        #expect(!DiskEntryPluginConfiguration.volumes.autoActivatesOnBoot)
        #expect(!DiskEntryPluginConfiguration.liveIO.autoActivatesOnBoot)
        #expect(!DiskEntryPluginConfiguration.speedTest.autoActivatesOnBoot)
        #expect(!DiskEntryPluginConfiguration.hardware.autoActivatesOnBoot)
    }

    @Test("all presets are required and stable")
    func enablement() {
        for preset in presets {
            #expect(preset.policy == .required)
            #expect(preset.stage == .stable)
        }
    }

    @Test("overview and speed test share the same history directory")
    func sharedHistory() {
        #expect(DiskEntryPluginConfiguration.overview.historyStoreDirectoryName == "DiskDeck")
        #expect(
            DiskEntryPluginConfiguration.overview.historyStoreDirectoryName
                == DiskEntryPluginConfiguration.speedTest.historyStoreDirectoryName
        )
    }
}
