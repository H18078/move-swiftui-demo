import Foundation

/// 消息内容：纯文本，或一组图片（可带“+N”）。
enum MessageBody: Hashable {
    case text(String)
    case photos([String], more: Int)
}

struct Message: Identifiable, Hashable {
    let id = UUID()
    let body: MessageBody
    let isMe: Bool
    var avatar: String? = nil
    var reactions: [String] = []
}

struct Booking: Identifiable, Hashable {
    let id = UUID()
    let time: String
    let title: String
    let place: String
    let image: String
    var isBooked: Bool = false
}

struct ChatPreview: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let subtitle: String
    let time: String
    let avatar: String
    var thumbnail: String? = nil
    var awaitingVote: Bool = false
}
