import Foundation

/// 邮箱文件夹。
///
/// M2 之后这些 role 会映射到 IMAP 的 SPECIAL-USE 标记
/// （\Inbox / \Sent / \Drafts / \Trash / \Junk / \Archive / \Flagged），
/// 所以这里的 rawValue 刻意跟 IMAP 的叫法对齐。
enum MailFolder: String, CaseIterable, Identifiable, Sendable {
    case inbox
    case flagged
    case drafts
    case sent
    case archive
    case junk
    case trash

    var id: String { rawValue }

    var title: String {
        switch self {
        case .inbox: return "收件箱"
        case .flagged: return "已加星标"
        case .drafts: return "草稿"
        case .sent: return "已发送"
        case .archive: return "归档"
        case .junk: return "垃圾邮件"
        case .trash: return "已删除"
        }
    }

    var symbol: String {
        switch self {
        case .inbox: return "tray.full.fill"
        case .flagged: return "star.fill"
        case .drafts: return "doc.text.fill"
        case .sent: return "paperplane.fill"
        case .archive: return "archivebox.fill"
        case .junk: return "exclamationmark.shield.fill"
        case .trash: return "trash.fill"
        }
    }

    var tint: String {
        switch self {
        case .inbox: return "blue"
        case .flagged: return "orange"
        case .drafts: return "gray"
        case .sent: return "green"
        case .archive: return "indigo"
        case .junk: return "yellow"
        case .trash: return "red"
        }
    }

    /// 主列表里展示的文件夹（不含归档与垃圾，避免侧栏过长）。
    static var primary: [MailFolder] {
        [.inbox, .flagged, .drafts, .sent, .archive]
    }
}
