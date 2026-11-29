import KernelCore
import LumiFactory
import PluginDiskInfo
import PluginThemePack
import SwiftUI
import WorkbenchRootView

/// DiskDeck 的宿主清单。
///
/// 品牌身份、窗口契约、存储与主题全部声明在这里；装配、窗口壳与生命周期
/// 由共享引擎 `LumiFactory` 解释执行。插件数组保持稳定顺序、禁止运行时扫描。
@MainActor
enum DiskDeckManifest {
    // MARK: - Theme

    /// 目录主题白名单：只加载品牌主题 `lumi`。
    nonisolated static let catalogThemeIDs = ["lumi"]

    /// 内置主题白名单：品牌主题 + 跟随系统 / 固定暗色 / 固定亮色。
    nonisolated static let builtinThemeIDs = ["lumi", "lumi-system", "lumi-dark", "lumi-light"]

    // MARK: - Root View

    /// 主窗口根布局：顶部工具栏 + 内容区。
    nonisolated static let rootViewLayout = RootViewLayoutConfiguration(
        showsToolbar: true,
        emptyStateTitle: String(
            localized: "No content",
            table: "Core",
            bundle: .main,
            comment: "Fallback shown when the content provider is unavailable"
        )
    )

    // MARK: - Manifest

    static var manifest: HostManifest {
        HostManifest(
            identity: HostIdentity(
                appName: "DiskDeck",
                loggerSubsystem: "com.coffic.diskdeck.app",
                mainWindowID: "diskdeck.main",
                settingsWindowID: "diskdeck.settings",
                accessibilityPrefix: "diskdeck",
                mainWindowMinimumSize: CGSize(width: 860, height: 560),
                mainWindowDefaultSize: CGSize(width: 1040, height: 740)
            ),
            makePlugins: { makePlugins() },
            storage: HostStorageConfiguration(
                stateStorePluginID: "com.coffic.diskdeck.plugin.plugin-manager"
            ),
            theme: HostThemeConfiguration(
                builtinThemeIDs: builtinThemeIDs,
                catalogThemeIDs: catalogThemeIDs
            ),
            rootViewLayout: rootViewLayout
        )
    }

    // MARK: - Plugin Assembly

    /// 稳定顺序的插件数组，order 越小越先启动。
    static func makePlugins() -> [any SuperPlugin] {
        [
            // order 79：品牌主题（只加载 lumi 主题，跟随系统 / 暗 / 亮）。
            ThemePackPlugin(
                id: "com.coffic.diskdeck.plugin.theme-pack",
                order: 79,
                policy: .alwaysOn,
                themeIDs: catalogThemeIDs
            ),
            // order 10：磁盘信息是唯一的内容来源，启动即激活入口。
            DiskInfoPlugin(configuration: .diskDeck),
        ]
    }
}
