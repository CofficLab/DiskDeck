import LumiUI
import SwiftUI

/// 实时 I/O 页：全盘读写吞吐、IOPS 与最近 60 秒历史。
struct DiskLiveIOView: View {
    @LumiTheme private var theme
    @ObservedObject private var viewModel: DiskLiveIOViewModel

    init(viewModel: DiskLiveIOViewModel) {
        self._viewModel = ObservedObject(wrappedValue: viewModel)
    }

    var body: some View {
        PluginSettingsScaffold(
            title: DiskInfoLocalization.string("Live I/O"),
            subtitle: DiskInfoLocalization.string("Real-time read and write throughput for all disks.")
        ) {
            AppSettingSection(title: nil) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        Image(systemName: "waveform.path.ecg")
                            .foregroundStyle(theme.primary)
                        Text(DiskInfoLocalization.string("Live Disk I/O"))
                            .font(.appBodyEmphasized)
                            .foregroundStyle(theme.textPrimary)
                        Spacer()
                        AppTag(
                            viewModel.isActive
                                ? DiskInfoLocalization.string("Active")
                                : DiskInfoLocalization.string("Idle"),
                            systemImage: "circle.fill",
                            style: viewModel.isActive ? .accent : .subtle
                        )
                        AppButton(
                            DiskInfoLocalization.string("Refresh"),
                            systemImage: "arrow.clockwise",
                            style: .ghost,
                            size: .small
                        ) {
                            viewModel.refreshNow()
                        }
                    }

                    HStack(alignment: .top, spacing: 24) {
                        DiskSpeedMetricView(
                            icon: "arrow.down.circle.fill",
                            color: theme.success,
                            title: DiskInfoLocalization.string("Read"),
                            speed: viewModel.readBytesPerSecond,
                            iops: viewModel.readIOPS
                        )
                        DiskSpeedMetricView(
                            icon: "arrow.up.circle.fill",
                            color: theme.warning,
                            title: DiskInfoLocalization.string("Write"),
                            speed: viewModel.writeBytesPerSecond,
                            iops: viewModel.writeIOPS
                        )
                    }

                    DiskIOSparkline(
                        read: viewModel.readHistory,
                        write: viewModel.writeHistory,
                        readColor: theme.success,
                        writeColor: theme.warning
                    )
                    .frame(height: 96)
                }
            }
        }
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
    }
}
