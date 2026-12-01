import SwiftUI

/// 会话列表行：头像 / 名称 + 摘要 / 时间 + 缩略图。
struct ChatRow: View {
    let chat: ChatPreview

    var body: some View {
        HStack(spacing: 12) {
            Avatar(name: chat.avatar, size: 42)

            VStack(alignment: .leading, spacing: 3) {
                Text(chat.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.ink)

                HStack(spacing: 4) {
                    if chat.awaitingVote {
                        Image(systemName: "hand.thumbsdown.fill")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Theme.inkSecondary)
                    }
                    Text(chat.subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 6) {
                Text(chat.time)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.inkTertiary)

                if let thumbnail = chat.thumbnail {
                    Image(thumbnail)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                } else {
                    Color.clear.frame(width: 44, height: 44)
                }
            }
        }
        .padding(.vertical, 9)
        .contentShape(Rectangle())
    }
}

#Preview {
    ZStack {
        AppBackground()
        VStack(spacing: 0) {
            ForEach(SampleData.chats) { ChatRow(chat: $0) }
        }
        .padding(.horizontal, Theme.screenPadding)
    }
}
