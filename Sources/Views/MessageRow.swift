import SwiftUI

struct MessageRow: View {
    let message: MailMessage

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            MonogramAvatar(sender: message.sender, size: 40)

            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(message.sender)
                        .font(.subheadline.weight(message.isUnread ? .semibold : .regular))
                        .foregroundStyle(message.isUnread ? Color.primary : Color.primary.opacity(0.82))
                        .lineLimit(1)

                    if message.isFlagged {
                        Image(systemName: "star.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Theme.signal)
                            .transition(.scale.combined(with: .opacity))
                    }

                    Spacer(minLength: 6)

                    Text(message.timeLabel)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .monospacedDigit()
                }

                Text(message.subject)
                    .font(.subheadline.weight(message.isUnread ? .medium : .regular))
                    .foregroundStyle(message.isUnread ? Color.primary : Color.secondary)
                    .lineLimit(1)

                HStack(alignment: .top, spacing: 6) {
                    Text(message.preview)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Spacer(minLength: 0)

                    trailingBadges
                }
                .padding(.top, 1)
            }

            if message.isUnread {
                Circle()
                    .fill(Theme.signal)
                    .frame(width: 7, height: 7)
                    .padding(.top, 6)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(Theme.card)
        }
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .strokeBorder(Theme.cardStroke, lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .animation(Theme.Motion.spring, value: message.isFlagged)
        .animation(Theme.Motion.spring, value: message.isUnread)
    }

    @ViewBuilder
    private var trailingBadges: some View {
        HStack(spacing: 5) {
            if message.threadCount > 1 {
                TinyTag(
                    text: "\(message.threadCount)",
                    symbol: "bubble.left.and.bubble.right.fill",
                    tint: Theme.signal
                )
            }
            if message.attachmentCount > 0 {
                Image(systemName: "paperclip")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.top, 1)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 10) {
            ForEach(SampleData.inbox.prefix(4)) { message in
                MessageRow(message: message)
            }
        }
        .padding()
    }
    .background(Theme.canvas)
}
