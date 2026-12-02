import KernelCore
import SwiftUI

/// 顺序测速插件：Blackmagic 风格测速 + 本地历史记录。
///
/// 视图模型由插件持有：切换入口不会取消正在进行的测速，
/// 只有插件被卸载（onShutdown）时才中止。
public final class DiskSpeedTestPlugin: DiskEntryPlugin {
    private let viewModel: DiskSpeedTestViewModel

    public init() {
        let viewModel = DiskSpeedTestViewModel()
        if let directoryName = DiskEntryPluginConfiguration.speedTest.historyStoreDirectoryName {
            viewModel.historyStore = DiskSpeedHistoryStore(directoryName: directoryName)
        }
        self.viewModel = viewModel
        super.init(
            configuration: .speedTest,
            makeContent: { AnyView(DiskSpeedTestView(viewModel: viewModel)) },
            willShutDown: { viewModel.cancel() }
        )
    }
}
