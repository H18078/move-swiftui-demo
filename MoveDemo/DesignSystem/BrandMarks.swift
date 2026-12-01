import SwiftUI

/// “move” 字标：小写 m + 圆环 + ve，圆环里一个点，对应设计稿的 logo。
struct LogoMark: View {
    var size: CGFloat = 22
    var color: Color = Theme.inkTertiary

    var body: some View {
        HStack(alignment: .center, spacing: size * 0.04) {
            Text("m")
            ring
            Text("ve")
        }
        .font(.system(size: size, weight: .bold))
        .tracking(-size * 0.05)
        .foregroundStyle(color)
        .accessibilityLabel("Move")
    }

    private var ring: some View {
        ZStack {
            Circle().strokeBorder(color, lineWidth: max(1, size * 0.13))
            Circle()
                .fill(color)
                .frame(width: size * 0.17, height: size * 0.17)
        }
        .frame(width: size * 0.60, height: size * 0.60)
        .offset(y: size * 0.015)
    }
}

/// 叠在一起的头像。
struct AvatarStack: View {
    let names: [String]
    var size: CGFloat = 22

    var body: some View {
        HStack(spacing: -size * 0.34) {
            ForEach(names.indices, id: \.self) { index in
                Image(names[index])
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .overlay { Circle().strokeBorder(Color.white, lineWidth: 1.4) }
            }
        }
    }
}

/// 圆形头像，没有图时回退到占位人像。
struct Avatar: View {
    let name: String?
    var size: CGFloat = 40

    var body: some View {
        Group {
            if let name {
                Image(name)
                    .resizable()
                    .scaledToFill()
            } else {
                Theme.ink.opacity(0.08)
                    .overlay {
                        Image(systemName: "person.fill")
                            .font(.system(size: size * 0.4))
                            .foregroundStyle(Theme.inkSecondary)
                    }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}
