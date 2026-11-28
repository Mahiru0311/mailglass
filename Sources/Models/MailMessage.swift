import Foundation

/// 一封邮件在列表里需要展示的最小信息集。
///
/// M2 接入 IMAP 后，这个结构会由 `SwiftMail` 的 ENVELOPE / BODYSTRUCTURE 结果填充。
struct MailMessage: Identifiable, Hashable, Sendable {
    let id = UUID()
    let account: AccountKind
    let sender: String
    let senderAddress: String
    let subject: String
    let preview: String
    let body: String
    let date: Date
    var isUnread: Bool
    var isFlagged: Bool

    /// 列表右侧的时间标签：今天显示时间，更早显示日期。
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
}
