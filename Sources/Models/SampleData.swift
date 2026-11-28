import Foundation

/// M0 / M1 阶段的占位数据。
///
/// 一旦 M2 的真实 IMAP 拉取可用，这里可以整体删掉。
enum SampleData {

    static var messages: [MailMessage] {
        let now = Date()
        return [
            MailMessage(
                account: .gmail,
                sender: "GitHub",
                senderAddress: "noreply@github.com",
                subject: "[mailglass] Build #1 已通过",
                preview: "你的工作流 Build 已在 macos-26 上成功运行，耗时 4 分 12 秒。",
                body: """
                你好 Mahiru，

                mailglass 的构建工作流 Build 已成功运行。

                运行环境：macos-26
                工具链：Xcode 26
                产物：Mailglass-unsigned-ipa

                你现在可以下载这个 IPA，用你自己的证书签名后安装到设备上。

                —— GitHub Actions
                """,
                date: now.addingTimeInterval(-8 * 60),
                isUnread: true,
                isFlagged: false
            ),
            MailMessage(
                account: .outlook,
                sender: "设计周报",
                senderAddress: "weekly@design.example.com",
                subject: "第 47 周：关于玻璃材质的三条经验",
                preview: "当背景本身有层次时，玻璃才会「透」得有意义；纯色背景下它只是一层模糊的灰。",
                body: """
                这周我们在浅色与深色两个模式下各测了 20 组配色，有三条结论值得记下来。

                一、玻璃需要背景有层次。纯色底上的玻璃只是一层灰雾，必须有内容在它下面流动，折射才成立。

                二、文字不要在玻璃上做细体。玻璃会吃掉 1px 的笔画，12pt 以下请至少用 medium 字重。

                三、动效要共享同一条曲线。每个元素各弹各的，看起来就是廉价。
                """,
                date: now.addingTimeInterval(-2 * 3600),
                isUnread: true,
                isFlagged: false
            ),
            MailMessage(
                account: .icloud,
                sender: "Apple",
                senderAddress: "no_reply@apple.com",
                subject: "你的订阅即将续期",
                preview: "iCloud+ 200GB 方案将于 3 天后自动续期，费用 ¥21.00 / 月。",
                body: "你的 iCloud+ 200GB 方案将于 3 天后自动续期。如需变更或取消，请前往设置 > Apple 账户 > 订阅。",
                date: now.addingTimeInterval(-5 * 3600),
                isUnread: false,
                isFlagged: true
            ),
            MailMessage(
                account: .qq,
                sender: "陈默",
                senderAddress: "chenmo@qq.com",
                subject: "Re: 那个 IMAP 的坑",
                preview: "QQ 邮箱必须用授权码，不能用登录密码。开启之后记得把 IMAP 服务单独打开一次。",
                body: """
                QQ 邮箱必须用授权码，不能用登录密码。

                顺序是：设置 → 账户 → 开启 IMAP/SMTP 服务 → 生成授权码。生成的这串 16 位字符就是密码。

                另外它默认只在 IMAP 里暴露「收件箱」和少数几个文件夹，其他要手动订阅，别以为是拉取失败。
                """,
                date: now.addingTimeInterval(-26 * 3600),
                isUnread: false,
                isFlagged: false
            ),
            MailMessage(
                account: .netease,
                sender: "网易邮箱团队",
                senderAddress: "service@mail.163.com",
                subject: "客户端授权密码已更新",
                preview: "你于今日修改了客户端授权密码，旧的授权密码已失效，请在各客户端重新登录。",
                body: "你于今日修改了客户端授权密码，旧的授权密码已失效。请在各客户端重新登录，或前往设置页重新生成。",
                date: now.addingTimeInterval(-3 * 24 * 3600),
                isUnread: false,
                isFlagged: false
            ),
            MailMessage(
                account: .gmail,
                sender: "GitHub",
                senderAddress: "noreply@github.com",
                subject: "安全提醒：检测到新的 Personal Access Token",
                preview: "一个 classic token 被创建，权限范围包含 repo、workflow、delete_repo、admin:org。",
                body: """
                我们检测到你的账户下创建了一个新的 classic personal access token。

                权限范围：repo, workflow, delete_repo, admin:org, admin:enterprise

                如果这不是你本人的操作，请立即前往 Settings → Developer settings 吊销该令牌。
                """,
                date: now.addingTimeInterval(-4 * 24 * 3600),
                isUnread: false,
                isFlagged: true
            )
        ]
    }
}
