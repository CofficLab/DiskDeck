import KernelCore
import ProviderActivityBar
import ProviderContentView
import ProviderRailView
import ProviderRootView
import ProviderToolbar
import SwiftUI

/// 磁盘域入口插件的公共基类。
///
/// 不是插件本身，只是把「注册 ActivityBar 入口 → 激活时接管主内容区 →
/// 关闭时撤回贡献」这条每个入口插件都一样的链路收敛到一处；
/// 具体内容由子类通过 `makeContent` 注入。五个入口插件各自独立注册，
/// 互不引用，共享的是包内模型与服务层。
@MainActor
open class DiskEntryPlugin: SuperPlugin {
    public let id: String
    public let order: Int
    public let metadata: PluginMetadata
    public let configuration: DiskEntryPluginConfiguration

    private let makeContent: @MainActor () -> AnyView
    private let willShutDown: @MainActor () -> Void

    public init(
        configuration: DiskEntryPluginConfiguration,
        makeContent: @escaping @MainActor () -> AnyView,
        willShutDown: @escaping @MainActor () -> Void = {}
    ) {
        self.configuration = configuration
        self.id = configuration.pluginID
        self.order = configuration.order
        self.metadata = PluginMetadata(
            id: configuration.pluginID,
            name: DiskInfoLocalization.string(configuration.titleKey),
            description: DiskInfoLocalization.string(configuration.descriptionKey),
            category: .system,
            stage: configuration.stage,
            policy: configuration.policy
        )
        self.makeContent = makeContent
        self.willShutDown = willShutDown
    }

    public func onBoot(kernel: KernelCoreContainer) throws {
        let contentView = kernel.resolveProvider((any ContentViewProviding).self)
        let railView = kernel.resolveProvider((any RailViewProviding).self)
        let rootView = kernel.resolveProvider((any RootViewProviding).self)
        let toolbar = kernel.resolveProvider((any ToolbarProviding).self)
        if let activityBar = kernel.resolveProvider((any ActivityBarProviding).self) {
            let entryID = "\(id).entry"
            activityBar.addItems([
                ActivityBarItem(
                    id: entryID,
                    title: DiskInfoLocalization.string(configuration.titleKey),
                    systemImage: configuration.systemImage,
                    order: order,
                    ownerPluginID: id
                ) { state in
                    if state == .activated {
                        toolbar?.setVisibleCategories([.global, .system])
                        contentView?.setContentView(self.makeContent())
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
            contentView?.setContentView(makeContent())
        }
    }

    public func onShutdown(kernel: KernelCoreContainer) throws {
        willShutDown()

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
