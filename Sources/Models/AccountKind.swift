import SwiftUI

/// 邮箱服务商类型。
///
/// M2 会为每个 case 补上真实的 IMAP / SMTP 主机与端口配置。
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

    /// 头像渐变色。
    var gradient: [Color] {
        switch self {
        case .gmail:
            return [Color(red: 0.93, green: 0.38, blue: 0.33), Color(red: 0.82, green: 0.22, blue: 0.20)]
        case .outlook:
            return [Color(red: 0.22, green: 0.51, blue: 0.94), Color(red: 0.11, green: 0.36, blue: 0.78)]
        case .icloud:
            return [Color(red: 0.36, green: 0.72, blue: 0.98), Color(red: 0.20, green: 0.52, blue: 0.92)]
        case .qq:
            return [Color(red: 0.30, green: 0.78, blue: 0.62), Color(red: 0.10, green: 0.60, blue: 0.46)]
        case .netease:
            return [Color(red: 0.96, green: 0.52, blue: 0.35), Color(red: 0.86, green: 0.32, blue: 0.22)]
        case .custom:
            return [Color(red: 0.56, green: 0.56, blue: 0.64), Color(red: 0.38, green: 0.38, blue: 0.46)]
        }
    }
}
