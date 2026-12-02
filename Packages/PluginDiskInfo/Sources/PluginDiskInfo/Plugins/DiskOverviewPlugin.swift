import KernelCore
import SwiftUI

/// 总览插件：存储摘要、实时活动、最近测速与硬件概况的着陆页。
public final class DiskOverviewPlugin: DiskEntryPlugin {
    public init() {
        let historyStore = DiskEntryPluginConfiguration.overview.historyStoreDirectoryName
            .flatMap { DiskSpeedHistoryStore(directoryName: $0) }
        let viewModel = DiskOverviewViewModel(historyStore: historyStore)
        super.init(configuration: .overview) {
            AnyView(DiskOverviewView(viewModel: viewModel))
        }
    }
}
