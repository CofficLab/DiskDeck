import Foundation
import PluginFileLog
import PluginSettingGeneral
import ProviderUninstall

/// DiskDeck 在共享插件中的品牌配置。
///
/// 共享包只保留 Lumi / Wakey 等内置预设；DiskDeck 的子系统、插件 id 与
/// 卸载文案集中在这里，避免散落在 manifest 的插件数组里。
enum DiskDeckBranding {
    static let websiteURLString = "https://coffic.cn/diskdeck"
    static let privacyPolicyURLString = "https://coffic.cn/privacy"
    static let termsOfServiceURLString = "https://coffic.cn/terms"

    nonisolated static let fileLog = FileLogBranding(
        applicationName: "DiskDeck",
        subsystem: "com.coffic.diskdeck",
        pluginID: "com.coffic.diskdeck.plugin.file-log",
        diagnosticsArchiveNamePrefix: "DiskDeck-Diagnostics"
    )

    nonisolated static let uninstall = UninstallBranding(
        applicationName: "DiskDeck",
        willUninstallNotificationName: "com.coffic.diskdeck.uninstall.will-uninstall",
        confirmationPhrase: String(
            localized: "Delete DiskDeck data",
            table: "Core",
            bundle: .main,
            comment: "Phrase the user must type before deleting DiskDeck data"
        ),
        applicationDataDisplayName: String(
            localized: "DiskDeck data",
            table: "Core",
            bundle: .main,
            comment: "Uninstall target label for DiskDeck application data"
        ),
        applicationDisplayName: String(
            localized: "DiskDeck app",
            table: "Core",
            bundle: .main,
            comment: "Uninstall target label for the DiskDeck app bundle"
        ),
        whitelistDescriptionName: "DiskDeck",
        bundleIdentifierPrefix: "com.coffic.diskdeck",
        legacyBundleIdentifier: "com.coffic.DiskDeck",
        appGroupIdentifiers: [],
        debugAppGroupIdentifiers: [],
        legacyApplicationSupportDirectories: ["DiskDeck"],
        keychainServices: [],
        debugKeychainServices: []
    )
}

extension SettingGeneralConfiguration {
    static var diskDeck: Self {
        Self(
            pluginID: "com.coffic.diskdeck.plugin.setting-general",
            loggerSubsystem: "com.coffic.diskdeck.plugin.setting-general",
            applicationName: "DiskDeck",
            description: "Registers the General settings entry with app info, diagnostics and uninstall.",
            openSettingsNotificationName: "lumi.openSettings",
            uninstallBranding: DiskDeckBranding.uninstall,
            showsUpdateChannelSection: false,
            showsCLIInstallSection: false,
            alwaysShowManualsSection: false,
            showsDiagnosticsSection: true,
            showsUninstallSection: true,
            privacyDescription: String(
                localized: "DiskDeck reads volume and disk information locally to display it. Nothing leaves your Mac.",
                table: "Core",
                bundle: .main,
                comment: "Privacy statement shown in General settings"
            ),
            websiteURLString: DiskDeckBranding.websiteURLString,
            privacyPolicyURLString: DiskDeckBranding.privacyPolicyURLString,
            termsOfServiceURLString: DiskDeckBranding.termsOfServiceURLString,
            registersOpenSettingsCommand: false
        )
    }
}
