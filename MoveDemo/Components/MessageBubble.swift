import SwiftUI

/// 一条消息：左侧头像 + 气泡（文本或图片）+ 可选的表情回复头像。
struct MessageBubble: View {
    let message: Message

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if message.isMe {
                Spacer(minLength: 46)
            } else {
                avatar
                    .padding(.top, 2)
            }

            VStack(alignment: message.isMe ? .trailing : .leading, spacing: 5) {
                content

                if !message.reactions.isEmpty {
                    AvatarStack(names: message.reactions, size: 19)
                        .padding(.trailing, 2)
                }
            }

            if !message.isMe {
                Spacer(minLength: 24)
            }
        }
    }

    @ViewBuilder
    private var avatar: some View {
        if let name = message.avatar {
            Avatar(name: name, size: 30)
        } else {
            LogoMark(size: 13, color: .white)
                .frame(width: 30, height: 30)
                .background(Theme.ink, in: Circle())
        }
    }

    @ViewBuilder
    private var content: some View {
        switch message.body {
        case .text(let string):
            Text(string)
                .font(.system(size: 14.5))
                .lineSpacing(3.5)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 258, alignment: .leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(fill, in: RoundedRectangle(cornerRadius: 21, style: .continuous))
                .shadow(color: .black.opacity(message.isMe ? 0.06 : 0.02), radius: 10, x: 0, y: 4)

        case .photos(let names, let more):
            PhotoGrid(names: names, more: more)
                .padding(4)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                .cardShadow()
        }
    }

    private var fill: Color {
        message.isMe ? Theme.bubbleOutgoing : Theme.bubbleIncoming
    }
}

/// 一条消息里的多图，最后一张带 +N。
struct PhotoGrid: View {
    let names: [String]
    var more: Int = 0

    var body: some View {
        HStack(spacing: 3) {
            ForEach(names.indices, id: \.self) { index in
                Image(names[index])
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 102)
                    .clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
                    .overlay(alignment: .bottomTrailing) {
                        if more > 0, index == names.count - 1 {
                            Text("+\(more)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 4)
                                .background(Color.black.opacity(0.5), in: Capsule())
                                .padding(5)
                        }
                    }
            }
        }
    }
}

#Preview {
    ZStack {
        AppBackground()
        ScrollView {
            VStack(spacing: 12) {
                ForEach(SampleData.messages) { MessageBubble(message: $0) }
            }
            .padding(.horizontal, Theme.screenPadding)
        }
    }
}
