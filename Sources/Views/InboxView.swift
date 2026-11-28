import SwiftUI

/// 收件箱。
///
/// 设计取舍（都是照着"不臃肿"这条来的）：
/// - 默认「全部账户」，一个列表看完所有邮箱
/// - 左上角一个账户徽章，点开才切到某个单独账户；不做横向筛选条，不做左右滑动切页
/// - 顶栏是渐进模糊，卡片滚上来在它下方虚化消融，不是被硬切一刀
struct InboxView: View {
    @Environment(MailStore.self) private var store

    @State private var scope: InboxScope = .all
    @State private var query = ""
    @State private var isSearching = false
    @State private var showSwitcher = false
    @FocusState private var searchFocused: Bool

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
            ZStack(alignment: .top) {
                CanvasBackground()

                list

                header
                    .zIndex(1)

                if showSwitcher {
                    switcherOverlay
                        .zIndex(2)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: MailMessage.self) { message in
                MessageDetailView(messageID: message.id)
            }
            .animation(Theme.Motion.gentle, value: scope)
            .animation(Theme.Motion.snappy, value: isSearching)
            .onChange(of: isSearching) { _, newValue in
                if newValue {
                    searchFocused = true
                } else {
                    query = ""
                    searchFocused = false
                }
            }
        }
    }

    // MARK: - 列表

    private var list: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.row) {
                summaryLine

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
            .padding(.top, 4)
            .padding(.bottom, 20)
        }
        .contentMargins(.top, Theme.Metric.headerHeight + 8, for: .scrollContent)
        // 悬浮底栏盖在内容之上，底部必须留出足够空间，否则最后一条被压住。
        .contentMargins(.bottom, Theme.Spacing.tabBarClearance, for: .scrollContent)
        .scrollIndicators(.hidden)
        .refreshable {
            // M2 之后换成真正的一轮 IMAP 同步
            try? await Task.sleep(for: .milliseconds(600))
        }
    }

    // MARK: - 顶栏

    private var header: some View {
        ProgressiveBlurHeader {
            HStack(spacing: 12) {
                if isSearching {
                    searchField
                } else {
                    switcherButton

                    VStack(alignment: .leading, spacing: 1) {
                        HStack(spacing: 4) {
                            Text("收件箱")
                                .font(.system(size: 21, weight: .bold, design: .rounded))
                                .tracking(-0.2)
                                .foregroundStyle(.primary)

                            Image(systemName: "chevron.down")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.tertiary)
                        }

                        Text(scopeSubtitle)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .contentTransition(.numericText())
                    }

                    Spacer(minLength: 0)

                    headerIcon("magnifyingglass") {
                        withAnimation(Theme.Motion.snappy) { isSearching = true }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.page)
        }
    }

    private func headerIcon(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 36, height: 36)
                .background {
                    Circle().fill(Theme.subtleFill)
                }
        }
        .buttonStyle(PressableButtonStyle(scale: 0.9))
        .accessibilityLabel("搜索邮件")
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)

            TextField("搜索发件人、主题或正文", text: $query)
                .font(.subheadline)
                .focused($searchFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }

            Button {
                withAnimation(Theme.Motion.snappy) { isSearching = false }
            } label: {
                Text("取消")
                    .font(.subheadline)
                    .foregroundStyle(Theme.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .frame(height: 38)
        .background {
            Capsule(style: .continuous).fill(Theme.subtleFill)
        }
        .overlay {
            Capsule(style: .continuous).strokeBorder(Theme.glassStroke, lineWidth: 0.5)
        }
    }

    private var switcherButton: some View {
        Button {
            withAnimation(Theme.Motion.snappy) { showSwitcher.toggle() }
        } label: {
            switcherBadge(size: 38)
        }
        .buttonStyle(PressableButtonStyle(scale: 0.92))
        .accessibilityLabel("切换账户")
    }

    private func switcherBadge(size: CGFloat) -> some View {
        Group {
            switch scope {
            case .all:
                SymbolBadge(
                    symbol: "tray.2.fill",
                    colors: [Theme.accent, Theme.accentDeep],
                    size: size,
                    circular: true
                )
            case .account(let kind):
                SymbolBadge(
                    symbol: kind.symbol,
                    colors: kind.badgeColors,
                    size: size,
                    circular: true
                )
            }
        }
    }

    // MARK: - 账户切换浮层

    private var switcherOverlay: some View {
        ZStack(alignment: .topLeading) {
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { closeSwitcher() }

            switcherPanel
                .padding(.leading, Theme.Spacing.page)
                .padding(.top, Theme.Metric.headerHeight + 6)
                .transition(
                    .asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.94, anchor: .topLeading)),
                        removal: .opacity
                    )
                )
        }
    }

    private var switcherPanel: some View {
        VStack(spacing: 2) {
            switcherRow(.all)

            HairLine()
                .padding(.horizontal, 8)
                .padding(.vertical, 4)

            ForEach(store.accounts, id: \.self) { kind in
                switcherRow(.account(kind))
            }
        }
        .padding(8)
        .frame(width: 226, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.panel, style: .continuous)
                .fill(.regularMaterial)
        }
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.panel, style: .continuous)
                .strokeBorder(Theme.glassStroke, lineWidth: 0.5)
        }
        .shadow(color: .black.opacity(0.18), radius: 26, y: 12)
    }

    private func switcherRow(_ target: InboxScope) -> some View {
        let selected = scope == target

        return Button {
            withAnimation(Theme.Motion.spring) { scope = target }
            closeSwitcher()
        } label: {
            HStack(spacing: 10) {
                badge(for: target, size: 26)

                Text(title(for: target))
                    .font(.footnote.weight(selected ? .semibold : .regular))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Spacer(minLength: 6)

                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.accent)
                    .opacity(selected ? 1 : 0)
            }
            .padding(.horizontal, 8)
            .frame(height: 40)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(selected ? Theme.accentWash : Color.clear)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }

    @ViewBuilder
    private func badge(for target: InboxScope, size: CGFloat) -> some View {
        switch target {
        case .all:
            SymbolBadge(
                symbol: "tray.2.fill",
                colors: [Theme.accent, Theme.accentDeep],
                size: size,
                circular: true
            )
        case .account(let kind):
            SymbolBadge(
                symbol: kind.symbol,
                colors: kind.badgeColors,
                size: size,
                circular: true
            )
        }
    }

    private func title(for target: InboxScope) -> String {
        switch target {
        case .all: return "全部账户"
        case .account(let kind): return kind.displayName
        }
    }

    private func closeSwitcher() {
        withAnimation(Theme.Motion.snappy) { showSwitcher = false }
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
        .padding(.bottom, 2)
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

    private var scopeSubtitle: String {
        "\(scopeTitle) · \(unreadSummary)"
    }

    private var unreadSummary: String {
        let unread = visibleMessages.count { $0.isUnread }
        return unread == 0 ? "全部已读" : "\(unread) 封未读"
    }

    // MARK: - 空态

    private var emptyState: some View {
        VStack(spacing: 12) {
            SymbolBadge(
                symbol: query.isEmpty ? "tray" : "magnifyingglass",
                colors: [Color(red: 0.60, green: 0.62, blue: 0.68), Color(red: 0.42, green: 0.44, blue: 0.50)],
                size: 52
            )

            VStack(spacing: 3) {
                Text(query.isEmpty ? "这个账户还没有邮件" : "没有匹配的邮件")
                    .font(.subheadline.weight(.medium))
                Text(query.isEmpty ? "下拉可以手动收取一次" : "换个关键词试试")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 72)
    }
}

/// 收件箱的查看范围。
enum InboxScope: Hashable {
    case all
    case account(AccountKind)
}
