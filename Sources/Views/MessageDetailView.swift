import SwiftUI

struct MessageDetailView: View {
    let message: MailMessage

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                Divider()
                    .overlay(Color.primary.opacity(0.06))

                Text(message.body)
                    .font(.body)
                    .lineSpacing(6)
                    .textSelection(.enabled)
            }
            .padding(20)
        }
        .background(Theme.canvas.ignoresSafeArea())
        .navigationTitle(message.subject)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            actionBar
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: message.account.gradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text(String(message.sender.prefix(1)))
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(message.sender)
                    .font(.headline)
                Text(message.senderAddress)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(message.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Spacer(minLength: 0)
        }
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            actionButton(title: "回复", symbol: "arrowshape.turn.up.left.fill")
            actionButton(title: "转发", symbol: "arrowshape.turn.up.right.fill")
            Spacer(minLength: 0)
            actionButton(title: "存档", symbol: "archivebox.fill")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }

    private func actionButton(title: String, symbol: String) -> some View {
        Button {
            // M3 / M4 接入真正的动作
        } label: {
            Label(title, systemImage: symbol)
                .font(.footnote.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .glassEffect(.regular.interactive(), in: .capsule)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        MessageDetailView(message: SampleData.messages[1])
    }
}
