import Foundation

/// Demo 假数据，文案沿用设计稿。
enum SampleData {

    static let bookings: [Booking] = [
        Booking(
            time: "Fri @ 7:30pm",
            title: "Surf Spot Point",
            place: "Uluwatu, Bali",
            image: "photo-surf"
        ),
        Booking(
            time: "Fri @ 7:30pm",
            title: "Sunset Restaurant",
            place: "Uluwatu, Bali",
            image: "photo-restaurant",
            isBooked: true
        )
    ]

    static let chats: [ChatPreview] = [
        ChatPreview(name: "Move", subtitle: "Your Bali itinerary is ready",
                    time: "9:12 AM", avatar: "avatar-2", thumbnail: "photo-temple"),
        ChatPreview(name: "Lee", subtitle: "Your Bali itinerary is ready",
                    time: "8:45 AM", avatar: "avatar-1", thumbnail: "photo-cliff"),
        ChatPreview(name: "Weekend Crew", subtitle: "Awaiting your vote",
                    time: "8:32 AM", avatar: "avatar-3", thumbnail: "photo-beach",
                    awaitingVote: true),
        ChatPreview(name: "Katy", subtitle: "Found a beautiful stay in Ubud",
                    time: "7:58 AM", avatar: "avatar-4"),
        ChatPreview(name: "Family Trip", subtitle: "Mom: Our flights are confirmed!",
                    time: "7:12 AM", avatar: "avatar-5", thumbnail: "photo-jungle"),
        ChatPreview(name: "Travel Buddies", subtitle: "Sam: Check the new itinerary",
                    time: "Yesterday", avatar: "avatar-6"),
        ChatPreview(name: "James", subtitle: "Perfect! Let's book the tickets.",
                    time: "Yesterday", avatar: "avatar-7"),
        ChatPreview(name: "Daniel", subtitle: "That place looks great!",
                    time: "Yesterday", avatar: "avatar-8", thumbnail: "photo-jungle"),
        ChatPreview(name: "Sarah", subtitle: "See you at the airport!",
                    time: "Yesterday", avatar: "avatar-1")
    ]

    static let messages: [Message] = [
        Message(body: .text("Any ideas for sunset spots near Uluwatu?"),
                isMe: false, avatar: "avatar-4"),
        Message(body: .text("Here are a few places I added to your trip plan."),
                isMe: false),
        Message(body: .photos(["photo-beach", "photo-jungle", "photo-sunset"], more: 2),
                isMe: false),
        Message(body: .text("Uluwatu, Bali looks amazing!"), isMe: true),
        Message(body: .text("The sunset view looks amazing!"), isMe: false, avatar: "avatar-4"),
        Message(
            body: .text("Uluwatu Temple is confirmed, and your group itinerary is ready. "
                        + "Enjoy breathtaking views, unforgettable moments, "
                        + "and an amazing Bali adventure together!"),
            isMe: false,
            reactions: ["avatar-2", "avatar-3", "avatar-5"]
        )
    ]
}
