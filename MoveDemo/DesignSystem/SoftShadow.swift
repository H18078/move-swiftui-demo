import SwiftUI

/// 设计稿里那种“大而软”的投影，单层 shadow 做不出来，需要 3 层叠加：
/// 贴地的窄阴影 + 中等扩散 + 很大半径的柔和环境光遮蔽。
extension View {
    func cardShadow() -> some View {
        self
            .shadow(color: .black.opacity(0.035), radius: 1.5, x: 0, y: 1)
            .shadow(color: .black.opacity(0.05), radius: 12, x: 0, y: 6)
            .shadow(color: .black.opacity(0.035), radius: 34, x: 0, y: 16)
    }

    func floatingShadow() -> some View {
        self
            .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 2)
            .shadow(color: .black.opacity(0.06), radius: 20, x: 0, y: 10)
    }
}
