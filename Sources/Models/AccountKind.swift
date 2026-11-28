import SwiftUI

/// 邮箱服务商类型。
///
/// 视觉上不再用渐变圆。真实的品牌标识是**平的**，渐变会让它看起来像模板生成的图标。
/// 这里给每个服务商一个低饱和的品牌色，只用在头像底和图标上。
enum AccountKind: String, CaseIterable, Identifiable, Sendable {
    case gmail
    case outlook
    case icloud
    case qq
    case netease
    case custom

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .gmail: return "Gmail"
        case .outlook: return "Outlook"
        case .icloud: return "iCloud"
        case .qq: return "QQ 邮箱"
        case .netease: return "网易邮箱"
        case .custom: return "自定义 IMAP"
        }
    }

    /// 头像上的字。
    var mark: String {
        switch self {
        case .gmail: return "M"
        case .outlook: return "O"
        case .icloud: return "i"
        case .qq: return "Q"
        case .netease: return "网"
        case .custom: return "@"
        }
    }

    /// 账户在列表里用的图标。
    var symbol: String {
        switch self {
        case .gmail: return "envelope.fill"
        case .outlook: return "square.grid.2x2.fill"
        case .icloud: return "cloud.fill"
        case .qq: return "bubble.left.and.bubble.right.fill"
        case .netease: return "leaf.fill"
        case .custom: return "server.rack"
        }
    }

    /// 品牌色：取真实品牌色再降一档饱和，不做渐变。
    var tint: Color {
        switch self {
        case .gmail: return Color(red: 0.75, green: 0.26, blue: 0.22)
        case .outlook: return Color(red: 0.16, green: 0.42, blue: 0.68)
        case .icloud: return Color(red: 0.28, green: 0.54, blue: 0.77)
        case .qq: return Color(red: 0.17, green: 0.49, blue: 0.72)
        case .netease: return Color(red: 0.71, green: 0.27, blue: 0.24)
        case .custom: return Color(red: 0.42, green: 0.44, blue: 0.48)
        }
    }

    /// 预设的 IMAP 主机。
    var imapHost: String {
        switch self {
        case .gmail: return "imap.gmail.com"
        case .outlook: return "outlook.office365.com"
        case .icloud: return "imap.mail.me.com"
        case .qq: return "imap.qq.com"
        case .netease: return "imap.163.com"
        case .custom: return "imap.example.com"
        }
    }

    /// 预设的 SMTP 主机。
    var smtpHost: String {
        switch self {
        case .gmail: return "smtp.gmail.com"
        case .outlook: return "smtp.office365.com"
        case .icloud: return "smtp.mail.me.com"
        case .qq: return "smtp.qq.com"
        case .netease: return "smtp.163.com"
        case .custom: return "smtp.example.com"
        }
    }

    /// 是否需要「授权码」而不是登录密码。
    var requiresAppPassword: Bool {
        switch self {
        case .qq, .netease: return true
        default: return false
        }
    }

    /// 域名后缀，用于根据邮箱地址反推服务商。
    var domains: [String] {
        switch self {
        case .gmail: return ["gmail.com", "googlemail.com"]
        case .outlook: return ["outlook.com", "hotmail.com", "live.com", "msn.com"]
        case .icloud: return ["icloud.com", "me.com", "mac.com"]
        case .qq: return ["qq.com", "foxmail.com"]
        case .netease: return ["163.com", "126.com", "yeah.net"]
        case .custom: return []
        }
    }

    /// 根据邮箱地址猜服务商。猜不中就是自定义。
    static func detect(from address: String) -> AccountKind {
        let lower = address.lowercased()
        guard let domain = lower.split(separator: "@").last.map(String.init) else {
            return .custom
        }
        for kind in AccountKind.allCases where kind.domains.contains(domain) {
            return kind
        }
        return .custom
    }
}
