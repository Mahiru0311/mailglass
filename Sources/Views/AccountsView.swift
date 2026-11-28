import SwiftUI

struct AccountsView: View {
    private var connected: [AccountKind] {
        Array(Set(SampleData.messages.map(\.account)))
            .sorted { $0.displayName < $1.displayName }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    connectedSection
                    addSection
                }
                .padding(Theme.pagePadding)
                .padding(.bottom, 40)
            }
            .background(Theme.canvas.ignoresSafeArea())
            .navigationTitle("账户")
        }
    }

    private var connectedSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("已连接")

            ForEach(connected) { kind in
                HStack(spacing: 13) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: kind.gradient,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Image(systemName: kind.symbol)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 42, height: 42)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(kind.displayName)
                            .font(.subheadline.weight(.semibold))
                        Text("IMAP · 已同步")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
                .padding(14)
                .background {
                    RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                        .fill(Theme.card)
                }
            }
        }
    }

    private var addSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("添加邮箱")

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                spacing: 10
            ) {
                ForEach(AccountKind.allCases) { kind in
                    Button {
                        // M2 接入真实的账户添加流程
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: kind.symbol)
                                .font(.system(size: 20, weight: .medium))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: kind.gradient,
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            Text(kind.displayName)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background {
                            RoundedRectangle(cornerRadius: Theme.chipRadius, style: .continuous)
                                .fill(Theme.card)
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.chipRadius, style: .continuous)
                                .strokeBorder(Color.primary.opacity(0.05), lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            Text("Gmail 与 Outlook 支持 OAuth 免授权码登录，QQ / 网易需要使用客户端授权密码。")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.top, 2)
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
            .padding(.leading, 4)
    }
}

#Preview {
    AccountsView()
}
