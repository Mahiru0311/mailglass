import SwiftUI

/// 收件箱。
///
/// 设计取舍（都是照着"不臃肿"这条来的）：
/// - 默认「全部账户」，一个列表看完所有邮箱
/// - 左上角一个圆头像，点开才切到某个单独账户；不做横向筛选条，不做左右滑动切页
/// - 标题下面只留一行统计文字，不放渐变卡片
struct InboxView: View {
    @Environment(MailStore.self) private var store

    @State private var scope: InboxScope = .all
    @State private var query = ""

    private var visibleMessages: [MailMessage] {
        let base = query.isEmpty
            ? store.list(in: .inbox)
            : store.search(query).filter { $0.folder == .inbox }

        switch scope {
        case .all:
            return base
        case .account(let kind):
            return base.filter { $0.account == kind }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: Theme.Spacing.row) {
                    summaryLine
                        .padding(.bottom, 2)

                    if visibleMessages.isEmpty {
                        emptyState
                    } else {
                        ForEach(visibleMessages) { message in
                            NavigationLink(value: message) {
                                MessageRow(message: message)
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.page)
                .padding(.top, 2)
                .padding(.bottom, 24)
            }
            .background { CanvasBackground() }
            .navigationTitle("收件箱")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $query, prompt: "搜索邮件")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    accountSwitcher
                }
            }
            .navigationDestination(for: MailMessage.self) { message in
                MessageDetailView(messageID: message.id)
            }
            .refreshable {
                // M2 之后换成真正的一轮 IMAP 同步
                try? await Task.sleep(for: .milliseconds(600))
            }
            .animation(Theme.Motion.gentle, value: scope)
        }
    }

    // MARK: - 账户切换

    private var accountSwitcher: some View {
        Menu {
            Button {
                scope = .all
            } label: {
                Label("全部账户", systemImage: "tray.2.fill")
            }

            Divider()

            ForEach(store.accounts, id: \.self) { kind in
                Button {
                    scope = .account(kind)
                } label: {
                    Label(kind.displayName, systemImage: kind.symbol)
                }
            }
        } label: {
            switcherBadge
        }
        .accessibilityLabel("切换账户")
    }

    private var switcherBadge: some View {
        Circle()
            .fill(scopeTint)
            .frame(width: 30, height: 30)
            .overlay {
                switch scope {
                case .all:
                    Image(systemName: "tray.2.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                case .account(let kind):
                    Text(kind.mark)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                }
            }
    }

    private var scopeTint: Color {
        switch scope {
        case .all:
            return Theme.ink
        case .account(let kind):
            return kind.tint
        }
    }

    // MARK: - 一行统计

    private var summaryLine: some View {
        HStack(spacing: 6) {
            Text(scopeTitle)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)

            Text("·")
                .font(.footnote)
                .foregroundStyle(.quaternary)

            Text(unreadSummary)
                .font(.footnote)
                .foregroundStyle(.secondary)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 4)
        .contentTransition(.numericText())
    }

    private var scopeTitle: String {
        switch scope {
        case .all:
            return "全部账户"
        case .account(let kind):
            return kind.displayName
        }
    }

    private var unreadSummary: String {
        let unread = visibleMessages.count { $0.isUnread }
        return unread == 0 ? "全部已读" : "\(unread) 封未读"
    }

    // MARK: - 空态

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: query.isEmpty ? "tray" : "magnifyingglass")
                .font(.system(size: 30, weight: .light))
                .foregroundStyle(.tertiary)
            Text(query.isEmpty ? "这个账户还没有邮件" : "没有匹配的邮件")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }
}

/// 收件箱的查看范围。
enum InboxScope: Hashable {
    case all
    case account(AccountKind)
}
