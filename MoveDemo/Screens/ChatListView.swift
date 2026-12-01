import SwiftUI

/// 会话列表：大标题 “Chat” + 行列表 + 底部渐隐 + 悬浮搜索条。
struct ChatListView: View {
    var onOpen: (ChatPreview) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    init(onOpen: @escaping (ChatPreview) -> Void = { _ in }) {
        self.onOpen = onOpen
    }

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    header

                    Text("Chat")
                        .font(.system(size: 40, weight: .semibold))
                        .tracking(-1.4)
                        .foregroundStyle(Theme.ink)
                        .padding(.top, 34)
                        .padding(.bottom, 12)

                    LazyVStack(spacing: 0) {
                        ForEach(filtered) { chat in
                            Button {
                                onOpen(chat)
                            } label: {
                                ChatRow(chat: chat)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, Theme.screenPadding)
                .padding(.top, 6)
                .padding(.bottom, 110)
            }
            .overlay(alignment: .bottom) {
                LinearGradient(
                    stops: [
                        .init(color: Theme.canvasBottom.opacity(0), location: 0),
                        .init(color: Theme.canvasBottom.opacity(0.82), location: 0.55),
                        .init(color: Theme.canvasBottom, location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 132)
                .allowsHitTesting(false)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    private var filtered: [ChatPreview] {
        guard !query.isEmpty else { return SampleData.chats }
        return SampleData.chats.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.subtitle.localizedCaseInsensitiveContains(query)
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            GlassCircleButton(systemName: "chevron.left") { dismiss() }
            Spacer()
            GlassCircleButton(systemName: "bell", badge: 2)
            GlassCircleButton(systemName: "line.3.horizontal")
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.inkTertiary)

                TextField("Search", text: $query)
                    .font(.system(size: 15))
                    .textFieldStyle(.plain)
                    .foregroundStyle(Theme.ink)

                Button {} label: {
                    Image(systemName: "mic")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Theme.inkTertiary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .frame(height: 54)
            .glass(Capsule(), interactive: false)

            GlassCircleButton(systemName: "square.and.pencil", size: 54)
            GlassCircleButton(systemName: "plus", size: 54)
        }
        .padding(.horizontal, Theme.screenPadding)
        .padding(.bottom, 6)
    }
}

#Preview {
    NavigationStack {
        ChatListView()
    }
}
