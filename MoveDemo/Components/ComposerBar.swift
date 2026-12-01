import SwiftUI

/// 底部输入条：左侧输入胶囊 + 右侧表情/发送的玻璃分组胶囊。
/// 放在 `.safeAreaInset(edge: .bottom)` 里，键盘会自动把它顶起来。
struct ComposerBar: View {
    @Binding var text: String
    var placeholder: String = "Type away."
    var showsFaceButton: Bool = true
    var onSend: () -> Void = {}

    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                TextField(placeholder, text: $text)
                    .font(.system(size: 15))
                    .textFieldStyle(.plain)
                    .foregroundStyle(Theme.ink)
                    .focused($focused)
                    .submitLabel(.send)
                    .onSubmit(send)

                Button {} label: {
                    Image(systemName: "mic")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Theme.inkTertiary)
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .frame(height: 54)
            .glass(Capsule(), interactive: false)

            HStack(spacing: 2) {
                if showsFaceButton {
                    Button {} label: {
                        Image(systemName: "face.smiling")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(Theme.inkSecondary)
                            .frame(width: 44, height: 46)
                    }
                    .buttonStyle(PressableButtonStyle())
                }

                Button(action: send) {
                    LogoMark(size: 15, color: .white)
                        .frame(width: 46, height: 46)
                        .background(Theme.ink, in: Circle())
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(4)
            .glass(Capsule(), interactive: false)
        }
        .padding(.horizontal, Theme.screenPadding)
    }

    private func send() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        text = ""
        onSend()
    }
}
