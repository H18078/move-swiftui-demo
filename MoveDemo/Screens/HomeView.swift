import SwiftUI

/// 首页：行程总览。大标题里混排图片，是本屏最有“设计感”的地方。
struct HomeView: View {
    var onOpenChats: () -> Void

    @State private var draft = ""

    init(onOpenChats: @escaping () -> Void = {}) {
        self.onOpenChats = onOpenChats
    }

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    header
                        .padding(.bottom, 40)

                    heroTitle

                    subtitle
                        .padding(.top, 20)

                    divider
                        .padding(.top, 28)

                    summaryRow
                        .padding(.top, 16)
                        .padding(.bottom, 14)

                    VStack(spacing: 12) {
                        ForEach(SampleData.bookings) { BookingCard(booking: $0) }
                    }

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, Theme.screenPadding)
                .padding(.top, 8)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ComposerBar(text: $draft)
                .padding(.bottom, 6)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - 片段

    private var header: some View {
        HStack(spacing: 10) {
            LogoMark(size: 21)
            Spacer()
            GlassCircleButton(systemName: "bell", badge: 2, action: onOpenChats)
            GlassCircleButton(systemName: "line.3.horizontal")
        }
    }

    /// 大标题 + 内嵌缩略图。`Text(Image(...))` 让图片跟文字一起换行，
    /// 圆角/圆形靠图片自身的透明通道实现（见 Tools/make_assets.py）。
    ///
    /// 注意 `+` 链里只能放返回 `Text` 的修饰符：`Text.foregroundStyle`（iOS 17+）和
    /// `Text.font` 都有返回 `Text` 的重载，而 `View.foregroundStyle` 返回 `some View`，
    /// 一旦用错就是 "binary operator '+' cannot be applied" 。
    private var heroTitle: some View {
        (
            Text("Weekend ")
            + Text("Escape to\n").foregroundStyle(Theme.inkTertiary)
            + Text(Image("chip-bali"))
            + Text(" Beautiful Bali\n")
            + Text(Image("chip-travelers"))
            + Text(" 3 traveler")
        )
        .font(.system(size: 36, weight: .semibold))
        .tracking(-1.1)
        .foregroundStyle(Theme.ink)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityLabel("Weekend Escape to Beautiful Bali, 3 travelers")
    }

    private var subtitle: some View {
        (
            Text("Sunset at ")
            + Text(Image("chip-mini"))
            + Text(" Uluwatu before dinner")
        )
        .font(.system(size: 16, weight: .medium))
        .foregroundStyle(Theme.ink)
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.inkTertiary.opacity(0.40))
            .frame(height: 0.7)
    }

    private var summaryRow: some View {
        HStack {
            Text("2 Booking, 2 Locations")
                .font(.system(size: 12))
                .foregroundStyle(Theme.inkSecondary)

            Spacer()

            HStack(spacing: 4) {
                Text("Timeline")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.ink)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Theme.inkSecondary)
            }
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
}
