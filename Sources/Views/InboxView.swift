import SwiftUI

struct InboxView: View {
    @State private var messages: [MailMessage] = SampleData.messages
    @State private var selectedAccount: AccountKind?
    @State private var query: String = ""

    private var filtered: [MailMessage] {
        messages.filter { message in
            let matchesAccount = selectedAccount.map { $0 == message.account } ?? true
            let matchesQuery = query.isEmpty
                || message.subject.localizedCaseInsensitiveContains(query)
                || message.sender.localizedCaseInsensitiveContains(query)
                || message.preview.localizedCaseInsensitiveContains(query)
            return matchesAccount && matchesQuery
        }
    }

    private var unreadCount: Int {
        messages.count { $0.isUnread }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    AccountFilterBar(selection: $selectedAccount, messages: messages)
                        .padding(.top, 4)

                    ForEach(filtered) { message in
                        NavigationLink(value: message) {
                            MessageRow(message: message)
                        }
                        .buttonStyle(.plain)
                    }

                    if filtered.isEmpty {
                        emptyState
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 110)
            }
            .background(Theme.canvas.ignoresSafeArea())
            .navigationTitle("收件箱")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if unreadCount > 0 {
                        Text("\(unreadCount) 未读")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .glassEffect(.regular, in: .capsule)
                    }
                }
            }
            .searchable(text: $query, prompt: "搜索发件人、主题、正文")
            .navigationDestination(for: MailMessage.self) { message in
                MessageDetailView(message: message)
            }
            .overlay(alignment: .bottomTrailing) {
                ComposeButton()
                    .padding(.trailing, 20)
                    .padding(.bottom, 18)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "tray")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(.tertiary)
            Text("这里没有邮件")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }
}

// MARK: - 账户筛选条

private struct AccountFilterBar: View {
    @Binding var selection: AccountKind?
    let messages: [MailMessage]

    private var kinds: [AccountKind] {
        AccountKind.allCases.filter { kind in
            messages.contains { $0.account == kind }
        }
    }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                chip(title: "全部", symbol: "tray.2.fill", kind: nil)
                ForEach(kinds) { kind in
                    chip(title: kind.displayName, symbol: kind.symbol, kind: kind)
                }
            }
            .padding(.vertical, 3)
            .padding(.horizontal, 1)
        }
        .scrollIndicators(.hidden)
    }

    private func chip(title: String, symbol: String, kind: AccountKind?) -> some View {
        let isOn = selection == kind
        return Button {
            withAnimation(Theme.spring) {
                selection = kind
            }
        } label: {
            Label(title, systemImage: symbol)
                .font(.footnote.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .foregroundStyle(isOn ? Color.white : Color.primary)
                .glassEffect(isOn ? .regular.tint(Theme.accent) : .regular, in: .capsule)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 悬浮写信键

private struct ComposeButton: View {
    var body: some View {
        Button {
            // M4 接入真正的写信流程
        } label: {
            Image(systemName: "square.and.pencil")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 56, height: 56)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
        .shadow(color: .black.opacity(0.10), radius: 14, y: 6)
    }
}

#Preview {
    InboxView()
}
