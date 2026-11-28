import Foundation
import SwiftMail

/// 邮件引擎。
///
/// M0 阶段这里只做一件事：证明 `SwiftMail` 这个 SPM 依赖能被正确解析、编译、链接。
/// M2 会在这里接上 `IMAPServer` / `SMTPServer`，把真实账户的邮件拉下来。
///
/// 为什么引擎和界面分开：协议层要处理连接复用、IDLE 保活、增量同步（QRESYNC），
/// 这些跟 SwiftUI 的生命周期完全不是一回事，混在一起以后没法改。
enum MailEngine {

    /// 当前使用的协议引擎版本，显示在设置页的「关于」里。
    static let engineName = "SwiftMail"

    /// 引擎支持的协议能力，M2 之后按实际探测结果填充。
    static var capabilities: [String] {
        ["IMAP4rev1", "IDLE 推送", "QRESYNC 增量同步", "MOVE", "SPECIAL-USE", "XOAUTH2"]
    }
}
