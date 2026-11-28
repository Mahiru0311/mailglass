import SwiftUI

struct MessageRow: View {
    let message: MailMessage

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            avatar

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(message.sender)
                        .font(.subheadline.weight(message.isUnread ? .bold : .medium))
                        .lineLimit(1)

                    if message.isFlagged {
                        Image(systemName: "star.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(.orange)
                    }

                    Spacer(minLength: 6)

                    Text(message.timeLabel)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                Text(message.subject)
                    .font(.subheadline.weight(message.isUnread ? .semibold : .regular))
                    .foregroundStyle(message.isUnread ? .primary : .secondary)
                    .lineLimit(1)

                Text(message.preview)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }

            if message.isUnread {
                Circle()
                    .fill(Theme.unread)
                    .frame(width: 7, height: 7)
                    .padding(.top, 7)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                .fill(Theme.card)
        }
        .overlay {
            RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.05), lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }

    private var avatar: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: message.account.gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Image(systemName: message.account.symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: 38, height: 38)
    }
}

#Preview {
    VStack(spacing: 10) {
        ForEach(SampleData.messages.prefix(3)) { message in
            MessageRow(message: message)
        }
    }
    .padding()
    .background(Theme.canvas)
}
