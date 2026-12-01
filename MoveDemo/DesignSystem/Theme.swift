import SwiftUI

/// 全局视觉变量：颜色、间距、字号。
enum Theme {

    // 画布
    static let canvasTop = Color(hex: 0xF8F7F5)
    static let canvasBottom = Color(hex: 0xECEAE7)
    static let canvas = Color(hex: 0xF3F2F0)

    // 文字
    static let ink = Color(hex: 0x17181A)
    static let inkSecondary = Color(hex: 0x9B9B9F)
    static let inkTertiary = Color(hex: 0xBCBCBF)

    // 气泡
    static let bubbleIncoming = Color(hex: 0xECEBE9)
    static let bubbleOutgoing = Color.white

    // 功能色
    static let booking = Color(hex: 0x34C46C)
    static let accent = Color(hex: 0x1E3A33)

    static let screenPadding: CGFloat = 22
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

/// 页面背景：极浅的暖灰，顶部一层白色柔光，接近设计稿的“棚拍”底。
struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Theme.canvasTop, Theme.canvasBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .overlay(alignment: .top) {
            RadialGradient(
                colors: [Color.white.opacity(0.95), Color.white.opacity(0)],
                center: .init(x: 0.5, y: 0.0),
                startRadius: 0,
                endRadius: 420
            )
        }
        .ignoresSafeArea()
    }
}

extension Font {
    static func display(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight)
    }
}
