import SwiftUI

/// 邮箱服务商类型。
///
/// 这里只保留**语义**（名字、协议主机、是否需要授权码）。
/// 视觉全部下放到 `GlassKit` 里的 `badgeColors`——模型层不该知道什么是渐变。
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

    /// 账户徽章上的语义图标（信封 / 云朵 / 气泡 …）。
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
