import SwiftUI

/// 玻璃材质封装，一套代码覆盖两个系统版本：
///
/// - iOS 26+（Xcode 26 / Swift 6.2 及以上）：走原生 Liquid Glass，`.glassEffect`
///   自带边缘折射、透镜与交互高光。
/// - iOS 17–25：用 `.ultraThinMaterial` + 顶部高光描边 + 双层投影做近似，
///   观感能到九成，但“折射”那种物理效果做不出来。
///
/// 注意最外层的 `#if compiler(>=6.2)`：iOS 26 的 API 只存在于 Xcode 26 的 SDK 里，
/// 只写 `if #available` 在旧 Xcode 上会直接编译失败（符号不存在），所以要按编译器版本隔离。
struct GlassSurface<S: InsettableShape>: ViewModifier {
    let shape: S
    var interactive: Bool = true

    @ViewBuilder
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            let glass: Glass = interactive ? .regular.interactive() : .regular
            content.glassEffect(glass, in: shape)
        } else {
            fallback(content)
        }
        #else
        fallback(content)
        #endif
    }

    private func fallback(_ content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: shape)
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.95), Color.white.opacity(0.28)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.9
                )
            }
            .overlay {
                shape
                    .strokeBorder(Color.white.opacity(0.22), lineWidth: 0.6)
                    .blur(radius: 1)
                    .offset(y: 0.7)
                    .mask { shape }
            }
            .shadow(color: .black.opacity(0.045), radius: 1.5, x: 0, y: 1)
            .shadow(color: .black.opacity(0.055), radius: 14, x: 0, y: 8)
    }
}

extension View {
    /// 给任意视图套一层玻璃材质。
    func glass<S: InsettableShape>(_ shape: S, interactive: Bool = true) -> some View {
        modifier(GlassSurface(shape: shape, interactive: interactive))
    }
}

/// 按压时轻微缩放的按钮样式（玻璃按钮需要一点触感反馈）。
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.26, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

/// 圆形玻璃按钮，可选右上角数字角标。
struct GlassCircleButton: View {
    let systemName: String
    var size: CGFloat = 42
    var badge: Int? = nil
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size * 0.36, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: size, height: size)
                .contentShape(Circle())
        }
        .buttonStyle(PressableButtonStyle())
        .glass(Circle(), interactive: true)
        .overlay(alignment: .topTrailing) {
            if let badge, badge > 0 {
                Text("\(badge)")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 18, height: 18)
                    .background(Theme.ink, in: Circle())
                    .overlay { Circle().strokeBorder(Color.white.opacity(0.9), lineWidth: 1.5) }
                    .offset(x: 2, y: -2)
            }
        }
    }
}
