import KernelCore

/// 磁盘域入口插件的品牌化参数。
///
/// 同一个包同时服务两个宿主：Lumi 只启用组合视图插件（DiskInfoPlugin），
/// DiskDeck 则把五个入口各拆成独立插件（总览 / 卷 / 实时 I/O / 顺序测速 / 硬件），
/// 每个入口由自己的插件负责注册与激活。
public struct DiskEntryPluginConfiguration: Sendable {
    public let pluginID: String
    public let order: Int
    public let policy: PluginEnablePolicy
    public let stage: PluginStage
    /// ActivityBar 入口与插件管理页的标题（本地化源串）。
    public let titleKey: String
    /// 插件管理页的描述（本地化源串）。
    public let descriptionKey: String
    public let systemImage: String
    /// 启动后是否立即激活自己的入口；着陆页插件需要，其余插件不抢焦点。
    public let autoActivatesOnBoot: Bool
    /// 测速历史持久化目录名（Application Support 下）；nil 表示不持久化。
    public let historyStoreDirectoryName: String?

    public init(
        pluginID: String,
        order: Int,
        policy: PluginEnablePolicy = .required,
        stage: PluginStage = .stable,
        titleKey: String,
        descriptionKey: String,
        systemImage: String,
        autoActivatesOnBoot: Bool = false,
        historyStoreDirectoryName: String? = nil
    ) {
        self.pluginID = pluginID
        self.order = order
        self.policy = policy
        self.stage = stage
        self.titleKey = titleKey
        self.descriptionKey = descriptionKey
        self.systemImage = systemImage
        self.autoActivatesOnBoot = autoActivatesOnBoot
        self.historyStoreDirectoryName = historyStoreDirectoryName
    }

    // MARK: - DiskDeck presets

    /// 总览：着陆页，启动即激活。与测速插件共享同一份历史文件。
    public static let overview = DiskEntryPluginConfiguration(
        pluginID: "com.coffic.diskdeck.plugin.overview",
        order: 10,
        titleKey: "Overview",
        descriptionKey: "Summary of storage, live activity, latest speed test and hardware.",
        systemImage: "gauge.with.needle",
        autoActivatesOnBoot: true,
        historyStoreDirectoryName: "DiskDeck"
    )

    public static let volumes = DiskEntryPluginConfiguration(
        pluginID: "com.coffic.diskdeck.plugin.volumes",
        order: 11,
        titleKey: "Volumes",
        descriptionKey: "Mounted volumes with capacity, tags and mount paths.",
        systemImage: "internaldrive"
    )

    public static let liveIO = DiskEntryPluginConfiguration(
        pluginID: "com.coffic.diskdeck.plugin.live-io",
        order: 12,
        titleKey: "Live I/O",
        descriptionKey: "Real-time read and write throughput for all disks.",
        systemImage: "waveform.path.ecg"
    )

    public static let speedTest = DiskEntryPluginConfiguration(
        pluginID: "com.coffic.diskdeck.plugin.speed-test",
        order: 13,
        titleKey: "Speed Test",
        descriptionKey: "Sequential read and write benchmark with ProRes capability check.",
        systemImage: "speedometer",
        historyStoreDirectoryName: "DiskDeck"
    )

    public static let hardware = DiskEntryPluginConfiguration(
        pluginID: "com.coffic.diskdeck.plugin.hardware",
        order: 14,
        titleKey: "Hardware",
        descriptionKey: "Physical disks and available health information.",
        systemImage: "memorychip"
    )
}
