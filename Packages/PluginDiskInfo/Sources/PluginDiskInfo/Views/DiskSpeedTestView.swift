import LumiUI
import SwiftUI

/// 顺序测速页：Blackmagic 风格测速卡片 + 本地历史记录。
///
/// 视图模型由插件持有，切换入口不会打断进行中的测速；
/// 历史按「全部 / 今天 / 本周」分段筛选。
struct DiskSpeedTestView: View {
    @LumiTheme private var theme
    @ObservedObject private var viewModel: DiskSpeedTestViewModel
    @State private var filterIndex = 0
    @State private var showsClearConfirmation = false

    init(viewModel: DiskSpeedTestViewModel) {
        self._viewModel = ObservedObject(wrappedValue: viewModel)
    }

    private var filters: [String] {
        [
            DiskInfoLocalization.string("All"),
            DiskInfoLocalization.string("Today"),
            DiskInfoLocalization.string("This Week"),
        ]
    }

    var body: some View {
        PluginSettingsScaffold(
            title: DiskInfoLocalization.string("Speed Test"),
            subtitle: DiskInfoLocalization.string(
                "Sequential read and write benchmark with ProRes capability check."
            )
        ) {
            VStack(alignment: .leading, spacing: 20) {
                DiskSpeedTestCard(viewModel: viewModel)
                historySection
            }
        }
        .onAppear {
            viewModel.refreshTargets()
            viewModel.loadHistory()
        }
        .confirmationDialog(
            DiskInfoLocalization.string("Clear speed test history?"),
            isPresented: $showsClearConfirmation
        ) {
            Button(DiskInfoLocalization.string("Clear"), role: .destructive) {
                viewModel.clearHistory()
            }
        }
    }

    // MARK: - History

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                AppSectionLabel(DiskInfoLocalization.string("History"))
                Spacer()
                if !viewModel.history.isEmpty {
                    AppButton(
                        DiskInfoLocalization.string("Clear"),
                        systemImage: "trash",
                        style: .ghost,
                        size: .small
                    ) {
                        showsClearConfirmation = true
                    }
                }
            }

            if filteredHistory.isEmpty {
                AppSettingSection(title: nil) {
                    AppEmptyState(
                        icon: "clock.arrow.circlepath",
                        title: DiskInfoLocalization.string("No speed tests yet"),
                        description: DiskInfoLocalization.string(
                            "Results will appear here after each run."
                        )
                    )
                }
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    AppSegmentedControl(filters, selection: $filterIndex, maxWidth: 300)
                    AppSettingSection(title: nil) {
                        VStack(spacing: 0) {
                            ForEach(Array(filteredHistory.enumerated()), id: \.offset) { index, result in
                                historyRow(result)
                                if index < filteredHistory.count - 1 {
                                    Divider()
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var filteredHistory: [DiskSpeedResult] {
        let calendar = Calendar.current
        switch filterIndex {
        case 1:
            return viewModel.history.filter { calendar.isDateInToday($0.completedAt) }
        case 2:
            return viewModel.history.filter {
                calendar.isDate($0.completedAt, equalTo: Date(), toGranularity: .weekOfYear)
            }
        default:
            return viewModel.history
        }
    }

    private func historyRow(_ result: DiskSpeedResult) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(result.targetName)
                    .font(.appBodyEmphasized)
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)
                Text(result.completedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.appMonoCaption)
                    .foregroundStyle(theme.textTertiary)
            }

            Spacer(minLength: 12)

            VStack(alignment: .trailing, spacing: 2) {
                Text(DiskFormat.speed(result.writeBytesPerSecond))
                    .font(.appCaption)
                    .foregroundStyle(theme.warning)
                    .monospacedDigit()
                Text(DiskFormat.speed(result.readBytesPerSecond))
                    .font(.appCaption)
                    .foregroundStyle(theme.success)
                    .monospacedDigit()
            }
        }
        .padding(.vertical, 8)
    }
}
