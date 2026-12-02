import LumiUI
import SwiftUI

/// 总览页：存储摘要、实时活动、最近测速与硬件概况的着陆页。
struct DiskOverviewView: View {
    @ObservedObject private var viewModel: DiskOverviewViewModel

    init(viewModel: DiskOverviewViewModel) {
        self._viewModel = ObservedObject(wrappedValue: viewModel)
    }

    var body: some View {
        OverviewDashboardView(viewModel: viewModel)
            .onAppear { viewModel.start() }
            .onDisappear { viewModel.stop() }
    }
}

private struct OverviewDashboardView: View {
    @LumiTheme private var theme
    @ObservedObject var viewModel: DiskOverviewViewModel

    private let relativeFormatter = RelativeDateTimeFormatter()

    var body: some View {
        PluginSettingsScaffold(
            title: DiskInfoLocalization.string("Overview"),
            subtitle: DiskInfoLocalization.string(
                "Summary of storage, live activity, latest speed test and hardware."
            )
        ) {
            VStack(alignment: .leading, spacing: 20) {
                summaryRow
                capacitySection
                hardwareSection
                privacyFooter
            }
        }
    }

    // MARK: - Summary row

    private var summaryRow: some View {
        HStack(alignment: .top, spacing: 12) {
            storageCard
            activityCard
            speedTestCard
        }
    }

    private var storageCard: some View {
        AppSettingSection(title: nil) {
            HStack(spacing: 14) {
                DonutView(
                    fraction: viewModel.usageFraction,
                    color: capacityTint(viewModel.usageFraction),
                    label: DiskFormat.percent(viewModel.usageFraction)
                )
                .frame(width: 72, height: 72)

                VStack(alignment: .leading, spacing: 4) {
                    Text(DiskInfoLocalization.string("Storage"))
                        .font(.appCaption)
                        .foregroundStyle(theme.textSecondary)
                    Text(DiskFormat.capacity(viewModel.usedCapacity))
                        .font(.appBodyEmphasized)
                        .foregroundStyle(theme.textPrimary)
                        .monospacedDigit()
                    Text(verbatim: "\(DiskInfoLocalization.string("Available")) \(DiskFormat.capacity(viewModel.availableCapacity))")
                        .font(.appCaption)
                        .foregroundStyle(theme.textTertiary)
                        .monospacedDigit()
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
    }

    private var activityCard: some View {
        AppSettingSection(title: nil) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Text(DiskInfoLocalization.string("Live Activity"))
                        .font(.appCaption)
                        .foregroundStyle(theme.textSecondary)
                    Spacer()
                    AppTag(
                        viewModel.isActive
                            ? DiskInfoLocalization.string("Active")
                            : DiskInfoLocalization.string("Idle"),
                        systemImage: "circle.fill",
                        style: viewModel.isActive ? .accent : .subtle
                    )
                }

                HStack(spacing: 16) {
                    miniMetric(
                        icon: "arrow.down.circle.fill",
                        color: theme.success,
                        title: DiskInfoLocalization.string("Read"),
                        speed: viewModel.readBytesPerSecond
                    )
                    miniMetric(
                        icon: "arrow.up.circle.fill",
                        color: theme.warning,
                        title: DiskInfoLocalization.string("Write"),
                        speed: viewModel.writeBytesPerSecond
                    )
                }

                DiskIOSparkline(
                    read: viewModel.readHistory,
                    write: viewModel.writeHistory,
                    readColor: theme.success,
                    writeColor: theme.warning
                )
                .frame(height: 40)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
    }

    private var speedTestCard: some View {
        AppSettingSection(title: nil) {
            VStack(alignment: .leading, spacing: 10) {
                Text(DiskInfoLocalization.string("Last Speed Test"))
                    .font(.appCaption)
                    .foregroundStyle(theme.textSecondary)

                if let result = viewModel.lastSpeedResult {
                    HStack(spacing: 16) {
                        miniMetric(
                            icon: "arrow.up.circle.fill",
                            color: theme.warning,
                            title: DiskInfoLocalization.string("Write"),
                            speed: result.writeBytesPerSecond
                        )
                        miniMetric(
                            icon: "arrow.down.circle.fill",
                            color: theme.success,
                            title: DiskInfoLocalization.string("Read"),
                            speed: result.readBytesPerSecond
                        )
                    }
                    Text(relativeFormatter.localizedString(for: result.completedAt, relativeTo: Date()))
                        .font(.appMonoCaption)
                        .foregroundStyle(theme.textTertiary)
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        Image(systemName: "speedometer")
                            .font(.title3)
                            .foregroundStyle(theme.textTertiary)
                        Text(DiskInfoLocalization.string("No speed test yet"))
                            .font(.appBodyEmphasized)
                            .foregroundStyle(theme.textPrimary)
                        Text(DiskInfoLocalization.string("Run a speed test to see results here."))
                            .font(.appCaption)
                            .foregroundStyle(theme.textTertiary)
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
    }

    private func miniMetric(icon: String, color: Color, title: String, speed: Double) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.appCaption)
                    .foregroundStyle(theme.textTertiary)
            }
            Text(DiskFormat.speed(speed))
                .font(.appBodyEmphasized)
                .foregroundStyle(theme.textPrimary)
                .monospacedDigit()
        }
    }

    // MARK: - Capacity details

    private var capacitySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            AppSectionLabel(DiskInfoLocalization.string("Capacity Details"))

            if viewModel.volumes.isEmpty {
                AppSettingSection(title: nil) {
                    AppEmptyState(
                        icon: "externaldrive.badge.questionmark",
                        title: DiskInfoLocalization.string("No volumes found"),
                        description: DiskInfoLocalization.string("Mounted volumes will appear here.")
                    )
                }
            } else {
                AppSettingSection(title: nil) {
                    VStack(spacing: 14) {
                        ForEach(viewModel.volumes) { volume in
                            capacityRow(volume)
                        }
                    }
                }
            }
        }
    }

    private func capacityRow(_ volume: VolumeSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: volume.isInternal ? "internaldrive" : "externaldrive")
                    .foregroundStyle(theme.textSecondary)
                Text(volume.name)
                    .font(.appBodyEmphasized)
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)
                Spacer()
                Text(verbatim: "\(DiskFormat.capacity(volume.used)) / \(DiskFormat.capacity(volume.total))")
                    .font(.appMonoCaption)
                    .foregroundStyle(theme.textSecondary)
                    .monospacedDigit()
            }
            CapacityBar(
                fraction: volume.usageFraction,
                color: capacityTint(volume.usageFraction)
            )
        }
    }

    private func capacityTint(_ fraction: Double) -> Color {
        switch fraction {
        case 0.9...: return theme.error
        case 0.75...: return theme.warning
        default: return theme.primary
        }
    }

    // MARK: - Hardware summary

    private var hardwareSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            AppSectionLabel(DiskInfoLocalization.string("Hardware"))

            if viewModel.physicalDisks.isEmpty {
                AppSettingSection(title: nil) {
                    AppEmptyState(
                        icon: "internaldrive",
                        title: DiskInfoLocalization.string("No disk hardware found"),
                        description: DiskInfoLocalization.string("Physical disks will appear here.")
                    )
                }
            } else {
                AppSettingSection(title: nil) {
                    VStack(spacing: 12) {
                        ForEach(viewModel.physicalDisks) { disk in
                            hardwareRow(disk)
                        }
                    }
                }
            }
        }
    }

    private func hardwareRow(_ disk: PhysicalDisk) -> some View {
        HStack(spacing: 10) {
            Image(systemName: disk.isExternal ? "externaldrive.fill" : "internaldrive.fill")
                .foregroundStyle(theme.primary)

            VStack(alignment: .leading, spacing: 2) {
                Text(disk.productName ?? DiskInfoLocalization.string("Unknown Disk"))
                    .font(.appBodyEmphasized)
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)
                Text(diskSubtitle(disk))
                    .font(.appCaption)
                    .foregroundStyle(theme.textSecondary)
            }

            Spacer(minLength: 8)

            if let size = disk.size {
                Text(DiskFormat.capacity(size))
                    .font(.appBodyEmphasized)
                    .foregroundStyle(theme.textPrimary)
                    .monospacedDigit()
            }
        }
    }

    private func diskSubtitle(_ disk: PhysicalDisk) -> String {
        let parts = [disk.mediumType, disk.interconnect].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? DiskInfoLocalization.string("Disk") : parts.joined(separator: " · ")
    }

    // MARK: - Footer

    private var privacyFooter: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.shield")
                .foregroundStyle(theme.textTertiary)
            Text(DiskInfoLocalization.string("All data is read on this Mac and never leaves it."))
                .font(.appCaption)
                .foregroundStyle(theme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }
}

/// 横向容量条：按占用比例填充，阈值颜色由调用方决定。
private struct CapacityBar: View {
    @LumiTheme private var theme
    let fraction: Double
    let color: Color

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(theme.textTertiary.opacity(0.15))
                Capsule()
                    .fill(color)
                    .frame(width: max(4, geometry.size.width * min(1, fraction)))
            }
        }
        .frame(height: 8)
    }
}
