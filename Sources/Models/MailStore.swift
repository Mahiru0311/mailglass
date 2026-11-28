import Foundation
import Observation

/// 界面层的数据源。
///
/// 它只做三件事：持有消息、按文件夹/账户筛选、把「已读 / 星标 / 删除」这类状态改动落地。
/// M2 之后这些方法内部会换成一跳一跳的 IMAP STORE 命令，但视图层不用改——
/// 这就是把状态收在这里、而不是散在视图里的理由。
@MainActor
@Observable
final class MailStore {
    var messages: [MailMessage]
    let accounts: [AccountKind]

    init(
        messages: [MailMessage] = SampleData.messages,
        accounts: [AccountKind] = SampleData.accounts
    ) {
        self.messages = messages
        self.accounts = accounts
    }

    // MARK: - 查询

    /// 收件箱未读数（角标用）。
    var unreadCount: Int {
        messages.count { $0.isUnread && $0.folder == .inbox }
    }

    func list(in folder: MailFolder) -> [MailMessage] {
        messages
            .filter { $0.folder == folder }
            .sorted { $0.date > $1.date }
    }

    func search(_ query: String) -> [MailMessage] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return [] }
        return messages
            .filter {
                $0.subject.localizedCaseInsensitiveContains(trimmed)
                    || $0.sender.localizedCaseInsensitiveContains(trimmed)
                    || $0.senderAddress.localizedCaseInsensitiveContains(trimmed)
                    || $0.preview.localizedCaseInsensitiveContains(trimmed)
            }
            .sorted { $0.date > $1.date }
    }

    func count(in folder: MailFolder) -> Int {
        messages.count { $0.folder == folder }
    }

    /// 某个文件夹里出现过的账户，按 allCases 的顺序排。
    func accounts(in folder: MailFolder) -> [AccountKind] {
        let present = Set(list(in: folder).map(\.account))
        return AccountKind.allCases.filter { present.contains($0) }
    }

    // MARK: - 改动

    private func index(of id: UUID) -> Int? {
        messages.firstIndex { $0.id == id }
    }

    func toggleFlag(_ id: UUID) {
        guard let index = index(of: id) else { return }
        messages[index].isFlagged.toggle()
    }

    func markRead(_ id: UUID) {
        guard let index = index(of: id), messages[index].isUnread else { return }
        messages[index].isUnread = false
    }

    func markUnread(_ id: UUID) {
        guard let index = index(of: id) else { return }
        messages[index].isUnread = true
    }

    /// 删除 = 移到「已删除」，跟 IMAP 的 \Trash 语义一致。
    func moveToTrash(_ id: UUID) {
        guard let index = index(of: id) else { return }
        messages[index].folder = .trash
    }

    func archive(_ id: UUID) {
        guard let index = index(of: id) else { return }
        messages[index].folder = .archive
    }
}
