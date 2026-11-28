import SwiftUI

struct FoldersView: View {
    @Environment(MailStore.self) private var store

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                CanvasBackground()

                ScrollView {
                    VStack(spacing: Theme.Spacing.section) {
                        folderSection
                        accountSection
                    }
                    .padding(.horizontal, Theme.Spacing.page)
                    .padding(.top, 4)
                    .padding(.bottom, Theme.Spacing.tabBarClearance + 12)
                }
                .contentMargins(.top, Theme.Metric.headerHeight + 8, for: .scrollContent)
                .scrollIndicators(.hidden)

                header
                    .zIndex(1)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: MailFolder.self) { folder in
                FolderDetailView(folder: folder)
            }
        }
    }

    private var header: some View {
        ProgressiveBlurHeader {
            HStack {
                Text("文件夹")
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                    .tracking(-0.2)
                    .foregroundStyle(.primary)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Spacing.page)
        }
    }

    private var folderSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "所有文件夹", detail: "\(store.messages.count) 封")

            GlassCard(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(MailFolder.primary, id: \.self) { folder in
                        NavigationLink(value: folder) {
                            folderRow(folder)
                        }
                        .buttonStyle(PressableButtonStyle(scale: 0.99))

                        if folder != MailFolder.primary.last {
                            HairLine()
                                .padding(.leading, 58)
                        }
                    }
                }
            }
        }
    }

    private func folderRow(_ folder: MailFolder) -> some View {
        HStack(spacing: 12) {
            SymbolBadge(symbol: folder.symbol, colors: folder.badgeColors, size: 34)

            Text(folder.title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)

            Spacer(minLength: 8)

            let count = store.count(in: folder)
            if count > 0 {
                Text("\(count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.quaternary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }

    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "按账户", detail: "\(store.accounts.count) 个")

            ForEach(store.accounts, id: \.self) { kind in
                GlassCard(padding: 12) {
                    HStack(spacing: 12) {
                        SymbolBadge(symbol: kind.symbol, colors: kind.badgeColors, size: 34)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(kind.displayName)
                                .font(.subheadline.weight(.medium))
                            Text(kind.imapHost)
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }

                        Spacer(minLength: 0)

                        let unread = store.list(in: .inbox).count {
                            $0.account == kind && $0.isUnread
                        }
                        if unread > 0 {
                            Text("\(unread)")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background {
                                    Capsule(style: .continuous).fill(Theme.signal)
                                }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 单个文件夹的邮件列表

struct FolderDetailView: View {
    @Environment(MailStore.self) private var store
    let folder: MailFolder

    private var messages: [MailMessage] {
        store.list(in: folder)
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.row) {
                if messages.isEmpty {
                    VStack(spacing: 12) {
                        SymbolBadge(
                            symbol: folder.symbol,
                            colors: folder.badgeColors,
                            size: 52
                        )
                        Text("这里还没有邮件")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 72)
                } else {
                    ForEach(messages) { message in
                        NavigationLink(value: message) {
                            MessageRow(message: message)
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.page)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background { CanvasBackground() }
        .navigationTitle(folder.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .navigationDestination(for: MailMessage.self) { message in
            MessageDetailView(messageID: message.id)
        }
    }
}
