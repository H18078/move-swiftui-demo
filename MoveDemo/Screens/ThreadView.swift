import SwiftUI

/// 会话详情：自定义顶栏（标题 + 成员状态）+ 消息流 + 输入条。
struct ThreadView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft = ""

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(SampleData.messages) { message in
                        MessageBubble(message: message)
                    }

                    typingIndicator
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, Theme.screenPadding)
                .padding(.top, 12)
                .padding(.bottom, 16)
            }
            .defaultScrollAnchor(.bottom)
        }
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ComposerBar(text: $draft)
                .padding(.bottom, 6)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    private var header: some View {
        HStack(spacing: 10) {
            GlassCircleButton(systemName: "chevron.left", size: 38) { dismiss() }

            Spacer()

            VStack(spacing: 2) {
                Text("Weekend Crew")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text("5 members, 4 online")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.inkSecondary)
            }

            Spacer()

            GlassCircleButton(systemName: "ellipsis", size: 38)
        }
        .padding(.horizontal, Theme.screenPadding)
        .padding(.top, 4)
        .padding(.bottom, 10)
        .background {
            LinearGradient(
                colors: [Theme.canvasTop, Theme.canvasTop.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
        }
    }

    private var typingIndicator: some View {
        HStack(spacing: 8) {
            LogoMark(size: 13, color: .white)
                .frame(width: 28, height: 28)
                .background(Theme.ink, in: Circle())

            Text("Gathering options...")
                .font(.system(size: 12))
                .foregroundStyle(Theme.inkSecondary)
        }
        .padding(.leading, 38)
        .opacity(0.85)
    }
}

#Preview {
    NavigationStack {
        ThreadView()
    }
}
