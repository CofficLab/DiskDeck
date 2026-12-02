import KernelCore
import SwiftUI

/// 实时 I/O 插件：全盘读写吞吐与 IOPS 的实时视图。
public final class DiskLiveIOPlugin: DiskEntryPlugin {
    public init() {
        let viewModel = DiskLiveIOViewModel()
        super.init(configuration: .liveIO) {
            AnyView(DiskLiveIOView(viewModel: viewModel))
        }
    }
}
