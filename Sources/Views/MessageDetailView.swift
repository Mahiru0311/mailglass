import SwiftUI

struct MessageDetailView: View {
    @Environment(MailStore.self) private var store
    @Environment(ChromeState.self) private var chrome: ChromeState?
    @Environment(\.dismiss) private var dismiss

    let messageID: UUID

    private var message: MailMessage? {
        store.messages.first { $0.id == messageID }
    }

    var body: some View {
        Group {
            if let message = message {
                content(for: message)
            } else {
                missingState
            }
        }
        .background { CanvasBackground() }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .onAppear {
            store.markRead(messageID)
            chrome?.isImmersive = true
        }
        .onDisappear {
            chrome?.isImmersive = false
        }
    }

    private func content(for message: MailMessage) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header(for: message)

                Text(message.subject)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .tracking(-0.2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(message.body)
                    .font(.body)
                    .lineSpacing(6)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)

                if message.attachmentCount > 0 {
                    attachments(for: message)
                }

                if message.threadCount > 1 {
                    threadNote(for: message)
                }

                Color.clear.frame(height: 8)
            }
            .padding(.horizontal, Theme.Spacing.page)
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            actionBar(for: message)
        }
    }

    // MARK: - 头部

    private func header(for message: MailMessage) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    MonogramAvatar(sender: message.sender, size: 44)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(message.sender)
                            .font(.headline)
                        Text(message.senderAddress)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)

                    SymbolBadge(
                        symbol: message.account.symbol,
                        colors: message.account.badgeColors,
                        size: 26
                    )
                }

                HairLine()

                VStack(alignment: .leading, spacing: 5) {
                    detailRow(label: "收件时间", value: message.fullDateLabel)
                    detailRow(
                        label: "收件人",
                        value: "mahiru@\(message.account.imapHost.replacingOccurrences(of: "imap.", with: ""))"
                    )
                    detailRow(label: "所属文件夹", value: message.folder.title)
                }
            }
        }
    }

    private func detailRow(label: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .frame(width: 62, alignment: .leading)
            Text(value)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
    }

    // MARK: - 附件

    private func attachments(for message: MailMessage) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "附件 \(message.attachmentCount)")

            ForEach(0..<message.attachmentCount, id: \.self) { index in
                HStack(spacing: 11) {
                    SymbolBadge(
                        symbol: index == 0 ? "doc.text.fill" : "photo.fill",
                        colors: [Theme.accent, Theme.accentDeep],
                        size: 36
                    )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(index == 0 ? "问题清单.pdf" : "截图 2026-11-26.png")
                            .font(.footnote.weight(.medium))
                            .lineLimit(1)
                        Text(index == 0 ? "312 KB" : "1.4 MB")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }

                    Spacer(minLength: 0)

                    Image(systemName: "arrow.down.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(.tertiary)
                }
                .padding(11)
                .background {
                    RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
                        .fill(Theme.card)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
                        .strokeBorder(Theme.cardStroke, lineWidth: 1)
                }
            }
        }
    }

    // MARK: - 会话提示

    private func threadNote(for message: MailMessage) -> some View {
        HStack(spacing: 9) {
            Image(systemName: "bubble.left.and.bubble.right.fill")
                .font(.system(size: 12))
                .foregroundStyle(Theme.accent)
            Text("这是 \(message.threadCount) 封往来的第 \(message.threadCount) 封")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text("查看全部")
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.accent)
        }
        .padding(13)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
                .fill(Theme.accentWash)
        }
    }

    // MARK: - 底部操作条

    private func actionBar(for message: MailMessage) -> some View {
        HStack(spacing: 10) {
            actionButton(symbol: "arrowshape.turn.up.left.fill", label: "回复")
            actionButton(symbol: "arrowshape.turn.up.right.fill", label: "转发")

            Spacer(minLength: 0)

            Button {
                withAnimation(Theme.Motion.spring) {
                    store.toggleFlag(message.id)
                }
            } label: {
                Image(systemName: message.isFlagged ? "star.fill" : "star")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(message.isFlagged ? Theme.signal : Color.secondary)
                    .frame(width: 40, height: 38)
                    .symbolEffect(.bounce, value: message.isFlagged)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .capsule)
            .accessibilityLabel(message.isFlagged ? "取消星标" : "加星标")

            Button {
                withAnimation(Theme.Motion.spring) {
                    store.archive(message.id)
                }
                dismiss()
            } label: {
                Image(systemName: "archivebox.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 40, height: 38)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .capsule)
            .accessibilityLabel("归档")

            Button {
                withAnimation(Theme.Motion.spring) {
                    store.moveToTrash(message.id)
                }
                dismiss()
            } label: {
                Image(systemName: "trash.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.red)
                    .frame(width: 40, height: 38)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .capsule)
            .accessibilityLabel("删除")
        }
        .padding(.horizontal, Theme.Spacing.page)
        .padding(.vertical, 8)
    }

    private func actionButton(symbol: String, label: String) -> some View {
        Button {
            // M4 接入真正的回复 / 转发
        } label: {
            Label(label, systemImage: symbol)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.primary)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .capsule)
    }

    private var missingState: some View {
        VStack(spacing: 12) {
            SymbolBadge(
                symbol: "envelope.badge.shield.half.filled",
                colors: [Color(red: 0.60, green: 0.62, blue: 0.68), Color(red: 0.42, green: 0.44, blue: 0.50)],
                size: 52
            )
            Text("这封邮件已经不在了")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NavigationStack {
        MessageDetailView(messageID: SampleData.inbox[1].id)
    }
    .environment(MailStore())
    .environment(ChromeState())
}
