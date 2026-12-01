import SwiftUI

/// 行程卡片：时间 / 标题 / 地点（+ 已预订徽标）/ 右侧缩略图。
struct BookingCard: View {
    let booking: Booking

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(booking.time)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.inkSecondary)

                Text(booking.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.ink)

                HStack(spacing: 7) {
                    Text(booking.place)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)

                    if booking.isBooked {
                        Text("Booking")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(Theme.booking, in: Capsule())
                    }
                }
            }

            Spacer(minLength: 0)

            Image(booking.image)
                .resizable()
                .scaledToFill()
                .frame(width: 78, height: 78)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .padding(14)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Color.white.opacity(0.9), lineWidth: 1)
        }
        .cardShadow()
    }
}

#Preview {
    ZStack {
        AppBackground()
        VStack(spacing: 12) {
            ForEach(SampleData.bookings) { BookingCard(booking: $0) }
        }
        .padding(Theme.screenPadding)
    }
}
