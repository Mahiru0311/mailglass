import SwiftUI
import UIKit

/// 写信页。当前只有界面，发送按钮不会真的发出去。
struct ComposeView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var recipient = ""
    @State private var carbonCopy = ""
    @State private var blindCopy = ""
    @State private var showCopyFields = false
    @State private var subject = ""
    @State private var draftBody = ""
    @State private var from: AccountKind = .gmail
    @State private var showFromPicker = false
    @State private var sentPulse = 0

    private var canSend: Bool {
        !recipient.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var sendFill: LinearGradient {
        LinearGradient(
            colors: [Theme.accent, Theme.accentDeep],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    fromRow
                    HairLine()
                    fieldRow(label: "收件人", text: $recipient, keyboard: .emailAddress, compact: true)
                    HairLine()
                    copyFields
                    HairLine()
                    fieldRow(label: "主题", text: $subject, keyboard: .default, compact: false)
                    HairLine()
                    editor
                }
                .background {
                    RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                        .fill(Theme.card)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                        .strokeBorder(Theme.cardStroke, lineWidth: 1)
                }
                .padding(.horizontal, Theme.Spacing.page)
                .padding(.top, 8)
            }
            .background { CanvasBackground() }
            .navigationTitle("新邮件")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        sentPulse += 1
                        dismiss()
                    } label: {
                        Text("发送")
                            .font(.footnote.weight(.semibold))
                            // 前景色显式钉死：可发送时是纯白，禁用时是次级灰。
                            // 之前禁用态是「灰底 + 白字」，深色模式下几乎看不见。
                            .foregroundStyle(canSend ? Theme.onAccent : Color.secondary)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 7)
                            .background {
                                Capsule(style: .continuous)
                                    .fill(canSend ? AnyShapeStyle(sendFill) : AnyShapeStyle(Theme.disabledFill))
                            }
                    }
                    .buttonStyle(PressableButtonStyle(scale: 0.94))
                    .disabled(!canSend)
                }
            }
            .safeAreaInset(edge: .bottom) {
                formatBar
            }
            .confirmationDialog("从哪个账户发送", isPresented: $showFromPicker) {
                ForEach(SampleData.accounts, id: \.self) { kind in
                    Button(kind.displayName) { from = kind }
                }
            }
        }
    }

    // MARK: - 发件账户

    private var fromRow: some View {
        Button {
            showFromPicker = true
        } label: {
            HStack(spacing: 10) {
                SymbolBadge(
                    symbol: from.symbol,
                    colors: from.badgeColors,
                    size: 28,
                    circular: true
                )

                Text("发件账户")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 0)

                Text(from.displayName)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.primary)

                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - 收件人 / 主题

    private func fieldRow(
        label: String,
        text: Binding<String>,
        keyboard: UIKeyboardType,
        compact: Bool
    ) -> some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 46, alignment: .leading)

            TextField("", text: text, prompt: Text(label == "主题" ? "填写主题" : "name@example.com"))
                .font(.footnote)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if compact && !showCopyFields {
                Button {
                    withAnimation(Theme.Motion.spring) {
                        showCopyFields = true
                    }
                } label: {
                    Text("抄送")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Theme.accent)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
    }

    @ViewBuilder
    private var copyFields: some View {
        if showCopyFields {
            VStack(spacing: 0) {
                HairLine()
                copyRow(label: "抄送", text: $carbonCopy)
                HairLine()
                copyRow(label: "密送", text: $blindCopy)
            }
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    private func copyRow(label: String, text: Binding<String>) -> some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 46, alignment: .leading)

            TextField("", text: text, prompt: Text("name@example.com"))
                .font(.footnote)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }

    // MARK: - 正文

    private var editor: some View {
        TextEditor(text: $draftBody)
            .font(.body)
            .scrollContentBackground(.hidden)
            .frame(minHeight: 300)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .overlay(alignment: .topLeading) {
                if draftBody.isEmpty {
                    Text("写点什么…")
                        .font(.body)
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 16)
                        .allowsHitTesting(false)
                }
            }
    }

    // MARK: - 格式条

    private var formatBar: some View {
        HStack(spacing: 2) {
            formatButton("bold")
            formatButton("italic")
            formatButton("underline")
            formatButton("list.bullet")
            formatButton("link")
            Spacer(minLength: 0)
            formatButton("paperclip")
            formatButton("photo")
        }
        .padding(6)
        .glassEffect(.regular, in: .capsule)
        .padding(.horizontal, Theme.Spacing.page)
        .padding(.bottom, 6)
    }

    private func formatButton(_ symbol: String) -> some View {
        Button {
            // 富文本编辑器接入后接上真实动作
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 38, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressableButtonStyle(scale: 0.9))
    }
}

#Preview {
    ComposeView()
}
