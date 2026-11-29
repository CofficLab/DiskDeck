import KernelCore
import ProviderActivityBar
import ProviderContentView
import ProviderRailView
import ProviderRootView
import ProviderToolbar
import SwiftUI

/// 磁盘信息插件的品牌化参数。
///
/// 同一个共享包同时服务 Lumi（侧栏应用）与 DiskDeck（单一用途 App）：
/// 两者只有插件 id、排序、启用策略和是否启动即激活入口不同。
public struct DiskInfoPluginConfiguration: Sendable {
    public var pluginID: String
    public var order: Int
    public var policy: PluginEnablePolicy
    public var stage: PluginStage
    /// 启动后是否立即激活自己的入口；单一用途宿主需要，通用宿主不能抢焦点。
    public var autoActivatesOnBoot: Bool

    public init(
        pluginID: String = "com.coffic.lumi.plugin.disk-info",
        order: Int = 260,
        policy: PluginEnablePolicy = .enabledByDefault,
        stage: PluginStage = .preview,
        autoActivatesOnBoot: Bool = false
    ) {
        self.pluginID = pluginID
        self.order = order
        self.policy = policy
        self.stage = stage
        self.autoActivatesOnBoot = autoActivatesOnBoot
    }

    /// DiskDeck 宿主的配置：唯一的内容来源，启动即显示。
    public static let diskDeck = DiskInfoPluginConfiguration(
        pluginID: "com.coffic.diskdeck.plugin.disk-info",
        order: 10,
        policy: .required,
        stage: .stable,
        autoActivatesOnBoot: true
    )
}

@MainActor
public final class DiskInfoPlugin: SuperPlugin {
    public let id: String
    public let order: Int
    public let metadata: PluginMetadata

    private let configuration: DiskInfoPluginConfiguration
    private var viewModel: DiskInfoViewModel?

    public init(configuration: DiskInfoPluginConfiguration = DiskInfoPluginConfiguration()) {
        self.configuration = configuration
        self.id = configuration.pluginID
        self.order = configuration.order
        self.metadata = PluginMetadata(
            id: configuration.pluginID,
            name: DiskInfoLocalization.string("Disk Info"),
            description: DiskInfoLocalization.string("Volumes, hardware and live I/O for this Mac."),
            category: .system,
            stage: configuration.stage,
            policy: configuration.policy
        )
    }

    public func onBoot(kernel: KernelCoreContainer) throws {
        let viewModel = DiskInfoViewModel()
        self.viewModel = viewModel

        let contentView = kernel.resolveProvider((any ContentViewProviding).self)
        let railView = kernel.resolveProvider((any RailViewProviding).self)
        let rootView = kernel.resolveProvider((any RootViewProviding).self)
        let toolbar = kernel.resolveProvider((any ToolbarProviding).self)
        if let activityBar = kernel.resolveProvider((any ActivityBarProviding).self) {
            let entryID = "\(id).entry"
            activityBar.addItems([
                ActivityBarItem(
                    id: entryID,
                    title: DiskInfoLocalization.string("Disk Info"),
                    systemImage: "internaldrive",
                    order: order,
                    ownerPluginID: id
                ) { state in
                    if state == .activated {
                        toolbar?.setVisibleCategories([.global, .system])
                        contentView?.setContentView(AnyView(DiskInfoView(viewModel: viewModel)))
                        rootView?.setRailView(nil)
                        rootView?.setContentHeaderViewHidden(true)
                    } else {
                        toolbar?.setVisibleCategories(Set(ToolbarItemCategory.allCases))
                        rootView?.setRailView(railView?.makeRailView())
                        rootView?.setRailViewVisible(railView?.hasVisibleTabs ?? false)
                        rootView?.setContentHeaderViewHidden(false)
                    }
                },
            ])
            if configuration.autoActivatesOnBoot {
                activityBar.activateItem(id: entryID)
            }
        } else {
            contentView?.setContentView(AnyView(DiskInfoView(viewModel: viewModel)))
        }
    }

    public func onShutdown(kernel: KernelCoreContainer) throws {
        viewModel?.stop()
        viewModel = nil

        let activityBar = kernel.resolveProvider((any ActivityBarProviding).self)
        activityBar?.removeItems(ids: ["\(id).entry"])

        let rootView = kernel.resolveProvider((any RootViewProviding).self)
        let railView = kernel.resolveProvider((any RailViewProviding).self)
        rootView?.setRailView(railView?.makeRailView())
        rootView?.setRailViewVisible(railView?.hasVisibleTabs ?? false)
        rootView?.setContentHeaderViewHidden(false)
        if activityBar == nil || activityBar?.activeItemID == nil {
            kernel.resolveProvider((any ContentViewProviding).self)?.setContentView(nil)
        }
    }
}
