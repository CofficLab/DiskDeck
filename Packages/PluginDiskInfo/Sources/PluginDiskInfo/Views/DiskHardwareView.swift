import LumiUI
import SwiftUI

/// 硬件页：物理磁盘规格卡片 + 尽力而为的健康信息。
///
/// App Store 沙盒应用读不到完整 SMART 数据；拿不到时诚实显示说明，
/// 而不是编造健康分数。
struct DiskHardwareView: View {
    @LumiTheme private var theme
    @ObservedObject private var viewModel: DiskHardwareViewModel

    init(viewModel: DiskHardwareViewModel) {
        self._viewModel = ObservedObject(wrappedValue: viewModel)
    }

    var body: some View {
        PluginSettingsScaffold(
            title: DiskInfoLocalization.string("Hardware"),
            subtitle: DiskInfoLocalization.string("Physical disks and available health information.")
        ) {
            VStack(alignment: .leading, spacing: 16) {
                if viewModel.physicalDisks.isEmpty {
                    AppSettingSection(title: nil) {
                        AppEmptyState(
                            icon: "internaldrive",
                            title: DiskInfoLocalization.string("No disk hardware found"),
                            description: DiskInfoLocalization.string("Physical disks will appear here.")
                        )
                    }
                } else {
                    ForEach(viewModel.physicalDisks) { disk in
                        VStack(alignment: .leading, spacing: 10) {
                            PhysicalDiskCard(disk: disk)
                            healthCard(for: disk)
                        }
                    }
                }
            }
        }
        .onAppear { viewModel.reload() }
    }

    @ViewBuilder
    private func healthCard(for disk: PhysicalDisk) -> some View {
        if let snapshot = viewModel.health(for: disk), snapshot.hasAnyData {
            AppSettingSection(title: nil) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "heart.text.square")
                            .foregroundStyle(theme.primary)
                        Text(DiskInfoLocalization.string("Health"))
                            .font(.appBodyEmphasized)
                            .foregroundStyle(theme.textPrimary)
                    }

                    LazyVGrid(
                        columns: [GridItem(.flexible(), alignment: .topLeading),
                                  GridItem(.flexible(), alignment: .topLeading)],
                        alignment: .leading,
                        spacing: 8
                    ) {
                        healthRow(
                            DiskInfoLocalization.string("Temperature"),
                            snapshot.temperatureCelsius.map { String(format: "%.1f °C", $0) }
                        )
                        healthRow(
                            DiskInfoLocalization.string("SMART"),
                            snapshot.smartCapable.map {
                                $0
                                    ? DiskInfoLocalization.string("Supported")
                                    : DiskInfoLocalization.string("Not supported")
                            }
                        )
                        healthRow(
                            DiskInfoLocalization.string("Wearout"),
                            snapshot.mediaWearoutPercent.map { DiskFormat.percent($0 / 100) }
                        )
                        healthRow(
                            DiskInfoLocalization.string("Power-On Hours"),
                            snapshot.powerOnHours.map { "\($0) h" }
                        )
                    }
                }
            }
        } else {
            AppStatusBanner(
                kind: .info,
                title: DiskInfoLocalization.string("SMART data isn't available to App Store apps."),
                message: DiskInfoLocalization.string(
                    "This Mac doesn't expose SMART or temperature sensors to sandboxed apps."
                )
            )
        }
    }

    private func healthRow(_ title: String, _ value: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.appCaption)
                .foregroundStyle(theme.textTertiary)
            Text(value ?? DiskInfoLocalization.string("Not available"))
                .font(.appBodyEmphasized)
                .foregroundStyle(theme.textSecondary)
                .monospacedDigit()
                .lineLimit(1)
        }
    }
}
