import SwiftUI

/// 添加账户流程。真实探测逻辑在 M2 接，这里把三步的状态机先搭好。
struct AddAccountView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var kind: AccountKind = .gmail
    @State private var address = ""
    @State private var secret = ""
    @State private var stage: Stage = .credential
    @State private var scanStep = 0

    enum Stage {
        case credential
        case detecting
        case done
    }

    private var canContinue: Bool {
        address.contains("@") && !secret.isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                switch stage {
                case .credential:
                    credentialStep
                        .transition(.opacity)
                case .detecting:
                    detectingStep
                        .transition(.opacity)
                case .done:
                    doneStep
                        .transition(.scale(scale: 0.96).combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { CanvasBackground() }
            .navigationTitle("添加账户")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
            .animation(Theme.Motion.gentle, value: stage)
        }
    }

    // MARK: - 第一步：凭据

    private var credentialStep: some View {
        ScrollView {
            VStack(spacing: 18) {
                providerPicker

                GlassCard(padding: 0) {
                    VStack(spacing: 0) {
                        HStack(spacing: 10) {
                            Text("邮箱")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(width: 52, alignment: .leading)
                            TextField(
                                "",
                                text: $address,
                                prompt: Text("name@example.com")
                            )
                            .font(.footnote)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .onChange(of: address) { _, newValue in
                                let detected = AccountKind.detect(from: newValue)
                                if detected != .custom {
                                    withAnimation(Theme.Motion.snappy) { kind = detected }
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 13)

                        HairLine()

                        HStack(spacing: 10) {
                            Text(kind.requiresAppPassword ? "授权码" : "密码")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(width: 52, alignment: .leading)
                            SecureField("", text: $secret, prompt: Text("••••••••"))
                                .font(.footnote)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 13)
                    }
                }

                if kind.requiresAppPassword {
                    hintRow(
                        symbol: "key.fill",
                        text: "\(kind.displayName) 不接受登录密码。请先在网页端的账户设置里开启 IMAP 服务并生成客户端授权密码。"
                    )
                }

                Button {
                    withAnimation(Theme.Motion.gentle) {
                        stage = .detecting
                    }
                } label: {
                    Text("下一步")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background {
                            RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
                                .fill(canContinue ? Theme.accent : Color.gray.opacity(0.3))
                        }
                }
                .buttonStyle(PressableButtonStyle(scale: 0.98))
                .disabled(!canContinue)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Spacing.page)
            .padding(.top, 10)
        }
    }

    private var providerPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "服务商")

            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(AccountKind.allCases) { item in
                        Button {
                            withAnimation(Theme.Motion.spring) { kind = item }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: item.symbol)
                                    .font(.system(size: 11, weight: .semibold))
                                Text(item.displayName)
                                    .font(.footnote.weight(.medium))
                            }
                            .foregroundStyle(kind == item ? Color.white : Color.primary.opacity(0.7))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(kind == item ? Theme.accent : Theme.card)
                            }
                            .overlay {
                                Capsule(style: .continuous)
                                    .strokeBorder(Theme.cardStroke, lineWidth: kind == item ? 0 : 1)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollIndicators(.hidden)
        }
    }

    // MARK: - 第二步：探测

    private var detectingStep: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 0)

            ZStack {
                ForEach(0..<3, id: \.self) { ring in
                    Circle()
                        .strokeBorder(Theme.accent.opacity(0.25), lineWidth: 1.5)
                        .frame(width: 76, height: 76)
                        .scaleEffect(scanStep > ring ? 1.55 : 1)
                        .opacity(scanStep > ring ? 0 : 0.9)
                        .animation(
                            .easeOut(duration: 1.1).delay(Double(ring) * 0.16),
                            value: scanStep
                        )
                }

                ZStack {
                    Circle()
                        .fill(kind.tint)
                    Image(systemName: kind.symbol)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 66, height: 66)
            }
            .padding(.bottom, 6)

            VStack(spacing: 6) {
                Text("正在探测服务器配置")
                    .font(.headline)
                Text(address.isEmpty ? "读取 DNS 与自动配置记录" : address)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 0) {
                scanLine(index: 0, text: "查询自动配置 (autoconfig)")
                scanLine(index: 1, text: "尝试 \(kind.imapHost):993")
                scanLine(index: 2, text: "尝试 \(kind.smtpHost):587")
            }
            .glassEffect(.regular, in: .rect(cornerRadius: Theme.Radius.card))

            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.page)
        .onAppear {
            runDetection()
        }
    }

    private func scanLine(index: Int, text: String) -> some View {
        let reached = scanStep > index
        return HStack(spacing: 10) {
            Group {
                if reached {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                } else {
                    ProgressView()
                        .controlSize(.mini)
                }
            }
            .frame(width: 16, height: 16)

            Text(text)
                .font(.caption)
                .foregroundStyle(reached ? Color.primary : Color.secondary)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .opacity(reached || scanStep == index ? 1 : 0.45)
        .animation(Theme.Motion.spring, value: scanStep)
    }

    private func runDetection() {
        Task { @MainActor in
            for step in 1...3 {
                try? await Task.sleep(for: .milliseconds(560))
                scanStep = step
            }
            try? await Task.sleep(for: .milliseconds(420))
            withAnimation(Theme.Motion.gentle) {
                stage = .done
            }
        }
    }

    // MARK: - 第三步：完成

    private var doneStep: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 0)

            ZStack {
                Circle()
                    .fill(.green.opacity(0.12))
                    .frame(width: 92, height: 92)
                Image(systemName: "checkmark")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(.green)
                    .symbolEffect(.bounce, value: stage)
            }

            VStack(spacing: 6) {
                Text("账户已就绪")
                    .font(.headline)
                Text("\(kind.displayName) · \(address)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            GlassCard(padding: 14) {
                VStack(alignment: .leading, spacing: 9) {
                    kv("收件服务器", "\(kind.imapHost):993 · TLS")
                    HairLine()
                    kv("发件服务器", "\(kind.smtpHost):587 · STARTTLS")
                    HairLine()
                    kv("认证方式", kind.requiresAppPassword ? "授权码 (LOGIN)" : "密码 (PLAIN)")
                    HairLine()
                    kv("同步范围", "最近 30 天 · 仅标题")
                }
            }
            .padding(.horizontal, 0)

            Button {
                dismiss()
            } label: {
                Text("开始使用")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background {
                        RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
                            .fill(Theme.accent)
                    }
            }
            .buttonStyle(PressableButtonStyle(scale: 0.98))

            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.page)
    }

    private func kv(_ key: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(key)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .frame(width: 66, alignment: .leading)
            Text(value)
                .font(.caption)
                .foregroundStyle(.primary)
            Spacer(minLength: 0)
        }
    }

    private func hintRow(symbol: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: symbol)
                .font(.system(size: 12))
                .foregroundStyle(.orange)
            Text(text)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
                .fill(Color.orange.opacity(0.09))
        }
    }
}

#Preview {
    AddAccountView()
}
