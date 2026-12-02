import KernelCore
import SwiftUI

/// 硬件插件：物理磁盘规格与尽力而为的健康信息。
public final class DiskHardwarePlugin: DiskEntryPlugin {
    public init() {
        let viewModel = DiskHardwareViewModel()
        super.init(configuration: .hardware) {
            AnyView(DiskHardwareView(viewModel: viewModel))
        }
    }
}
