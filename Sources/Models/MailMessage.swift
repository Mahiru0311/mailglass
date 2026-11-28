import Foundation

/// 一封邮件在列表里需要展示的最小信息集。
///
/// M2 接入 IMAP 后，这个结构由 `SwiftMail` 的 ENVELOPE / BODYSTRUCTURE 结果填充，
/// 字段名刻意对齐 IMAP 语义（flags -> isUnread / isFlagged）。
struct MailMessage: Identifiable, Hashable, Sendable {
    let id: UUID
    let account: AccountKind
    let sender: String
    let senderAddress: String
    let subject: String
    let preview: String
    let body: String
    let date: Date
    var isUnread: Bool
    var isFlagged: Bool
    var folder: MailFolder
    /// 附件数量，0 表示无附件。
    let attachmentCount: Int
    /// 会话内的邮件数，1 表示单封。
    let threadCount: Int

    init(
        id: UUID = UUID(),
        account: AccountKind,
        sender: String,
        senderAddress: String,
        subject: String,
        preview: String,
        body: String,
        date: Date,
        isUnread: Bool = false,
        isFlagged: Bool = false,
        folder: MailFolder = .inbox,
        attachmentCount: Int = 0,
        threadCount: Int = 1
    ) {
        self.id = id
        self.account = account
        self.sender = sender
        self.senderAddress = senderAddress
        self.subject = subject
        self.preview = preview
        self.body = body
        self.date = date
        self.isUnread = isUnread
        self.isFlagged = isFlagged
        self.folder = folder
        self.attachmentCount = attachmentCount
        self.threadCount = threadCount
    }

    /// 头像上的字：发件人首字（中文取首字，英文取首字母）。
    var initial: String {
        let trimmed = sender.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = trimmed.first else { return "?" }
        return String(first).uppercased()
    }

    /// 列表右侧的时间标签：今天显示时间，昨天显示「昨天」，更早显示日期。
    var timeLabel: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return date.formatted(date: .omitted, time: .shortened)
        }
        if calendar.isDateInYesterday(date) {
            return "昨天"
        }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    /// 详情页的完整日期。
    var fullDateLabel: String {
        date.formatted(date: .complete, time: .shortened)
    }
}
