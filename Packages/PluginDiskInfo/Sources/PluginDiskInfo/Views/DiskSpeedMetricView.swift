import LumiUI
import SwiftUI

/// 读 / 写单侧指标（图标 + 标题 + 速率 + IOPS），总览与实时 I/O 页共用。
struct DiskSpeedMetricView: View {
    @LumiTheme private var theme

    let icon: String
    let color: Color
    let title: String
    let speed: Double
    let iops: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.appCaption)
                    .foregroundStyle(theme.textSecondary)
            }
            Text(DiskFormat.speed(speed))
                .font(.appSectionTitle)
                .foregroundStyle(theme.textPrimary)
                .monospacedDigit()
            Text(DiskFormat.iops(iops))
                .font(.appMonoCaption)
                .foregroundStyle(theme.textTertiary)
                .monospacedDigit()
        }
    }
}
