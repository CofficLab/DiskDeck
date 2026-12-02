import KernelCore
import SwiftUI

/// 卷插件：已挂载卷的容量卡片网格。
public final class DiskVolumesPlugin: DiskEntryPlugin {
    public init() {
        let viewModel = DiskVolumesViewModel()
        super.init(configuration: .volumes) {
            AnyView(DiskVolumesView(viewModel: viewModel))
        }
    }
}
