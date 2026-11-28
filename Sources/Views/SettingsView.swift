import SwiftUI

struct SettingsView: View {
    @Environment(MailStore.self) private var store

    @State private var showAddAccount = false
    @State private var backgroundRefresh = true
    @State private var blockRemoteImages = true
    @State private var faceIDLock = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                CanvasBackground()

                ScrollView {
                    VStack(spacing: Theme.Spacing.section) {
                        accountSection
                        syncSection
                        privacySection
                        aboutSection
                        engineSection
                    }
                    .padding(.horizontal, Theme.Spacing.page)
                    .padding(.top, 4)
                    // 底部必须让出悬浮底栏，"关于"卡片最后一行曾被压住
                    .padding(.bottom, Theme.Spacing.tabBarClearance + 12)
                }
                .contentMargins(.top, Theme.Metric.headerHeight + 8, for: .scrollContent)
                .scrollIndicators(.hidden)

                header
                    .zIndex(1)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAddAccount) {
                AddAccountView()
            }
        }
    }

    // MARK: - 顶栏

    private var header: some View {
        ProgressiveBlurHeader {
            HStack {
                Text("设置")
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                    .tracking(-0.2)
                    .foregroundStyle(.primary)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Spacing.page)
        }
    }

    // MARK: - 账户（并入设置，不再单独占一个标签）

    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "账户", detail: "\(store.accounts.count) 个")

            GlassCard(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(store.accounts, id: \.self) { kind in
                        accountRow(kind)
                        HairLine().padding(.leading, 58)
                    }

                    Button {
                        showAddAccount = true
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Theme.subtleFill)
                                    .frame(width: 34, height: 34)
                                Image(systemName: "plus")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(Theme.accent)
                            }

                            Text("添加账户")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Theme.accent)

                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressableButtonStyle(scale: 0.99))
                }
            }
        }
    }

    private func accountRow(_ kind: AccountKind) -> some View {
        HStack(spacing: 12) {
            SymbolBadge(symbol: kind.symbol, colors: kind.badgeColors, size: 34)

            VStack(alignment: .leading, spacing: 2) {
                Text(kind.displayName)
                    .font(.subheadline)
                Text(kind.imapHost)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Spacer(minLength: 8)

            Text("已连接")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }

    // MARK: - 同步

    private var syncSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "同步")

            GlassCard(padding: 0) {
                toggleRow("后台收取新邮件", subtitle: "IMAP IDLE + 后台刷新", isOn: $backgroundRefresh)
            }
        }
    }

    // MARK: - 隐私

    private var privacySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "隐私")

            GlassCard(padding: 0) {
                VStack(spacing: 0) {
                    toggleRow("拦截远程图片", subtitle: "防止追踪像素回传", isOn: $blockRemoteImages)
                    HairLine().padding(.leading, 14)
                    toggleRow("用面容 ID 锁定", subtitle: "启动时验证身份", isOn: $faceIDLock)
                }
            }
        }
    }

    // MARK: - 关于

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "关于")

            GlassCard(padding: 0) {
                VStack(spacing: 0) {
                    infoRow("版本", "0.2.0")
                    HairLine().padding(.leading, 14)
                    infoRow("邮件引擎", "\(MailEngine.engineName) 1.18.0")
                    HairLine().padding(.leading, 14)
                    infoRow("本地邮件", "\(store.messages.count) 封")
                }
            }
        }
    }

    // MARK: - 协议支持

    private var engineSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "协议支持", detail: "由引擎探测")

            GlassCard(padding: 14) {
                FlowRow(spacing: 6) {
                    ForEach(MailEngine.capabilities, id: \.self) { capability in
                        Text(capability)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(Theme.subtleFill)
                            }
                    }
                }
            }
        }
    }

    // MARK: - 行

    private func toggleRow(_ title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer(minLength: 8)
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(Theme.accent)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }

    private func infoRow(_ key: String, _ value: String) -> some View {
        HStack {
            Text(key)
                .font(.subheadline)
            Spacer(minLength: 8)
            Text(value)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

/// 自动换行的横向排列。
/// SwiftUI 没有内建 FlowLayout，这个用 Layout 协议写的极简版本足够装能力标签，
/// 比引一个布局库划算。
struct FlowRow: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth, rowWidth > 0 {
                totalHeight += rowHeight + spacing
                rowWidth = 0
                rowHeight = 0
            }
            rowWidth += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        totalHeight += rowHeight
        return CGSize(width: maxWidth == .infinity ? rowWidth : maxWidth, height: totalHeight)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(
                at: CGPoint(x: x, y: y),
                anchor: .topLeading,
                proposal: ProposedViewSize(size)
            )
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
