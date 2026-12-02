import LumiUI
import SwiftUI

/// 卷页：已挂载卷的容量卡片网格。
struct DiskVolumesView: View {
    @LumiTheme private var theme
    @ObservedObject private var viewModel: DiskVolumesViewModel

    init(viewModel: DiskVolumesViewModel) {
        self._viewModel = ObservedObject(wrappedValue: viewModel)
    }

    var body: some View {
        PluginSettingsScaffold(
            title: DiskInfoLocalization.string("Volumes"),
            subtitle: DiskInfoLocalization.string("Mounted volumes with capacity, tags and mount paths.")
        ) {
            VStack(alignment: .leading, spacing: 12) {
                footerRow

                if viewModel.volumes.isEmpty {
                    AppSettingSection(title: nil) {
                        AppEmptyState(
                            icon: "externaldrive.badge.questionmark",
                            title: DiskInfoLocalization.string("No volumes found"),
                            description: DiskInfoLocalization.string("Mounted volumes will appear here.")
                        )
                    }
                } else {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 320), spacing: 12)],
                        spacing: 12
                    ) {
                        ForEach(viewModel.volumes) { volume in
                            VolumeCardView(volume: volume)
                        }
                    }
                }
            }
        }
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
    }

    private var footerRow: some View {
        HStack(spacing: 8) {
            if let updated = viewModel.lastUpdated {
                Text(
                    "\(DiskInfoLocalization.string("Last updated")) \(updated.formatted(date: .omitted, time: .shortened))"
                )
                .font(.appMonoCaption)
                .foregroundStyle(theme.textTertiary)
            }
            Spacer()
            AppButton(
                DiskInfoLocalization.string("Refresh"),
                systemImage: "arrow.clockwise",
                style: .ghost,
                size: .small
            ) {
                viewModel.reload()
            }
        }
    }
}
