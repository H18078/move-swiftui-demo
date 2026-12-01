import SwiftUI

enum Route: Hashable {
    case chats
    case thread
}

/// 三个屏幕的导航：首页 → 会话列表 → 会话详情。
struct RootView: View {
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(onOpenChats: { path.append(.chats) })
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .chats:
                        ChatListView(onOpen: { _ in path.append(.thread) })
                    case .thread:
                        ThreadView()
                    }
                }
        }
        .tint(Theme.ink)
    }
}

#Preview {
    RootView()
}
