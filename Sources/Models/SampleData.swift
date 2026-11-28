import Foundation

/// 界面阶段的占位数据。
///
/// 一旦 M2 的真实 IMAP 拉取可用，这个文件整体删掉即可——
/// 界面层只依赖 `[MailMessage]`，不依赖数据从哪来。
enum SampleData {

    static var messages: [MailMessage] {
        let now = Date()

        return [
            MailMessage(
                account: .gmail,
                sender: "GitHub",
                senderAddress: "noreply@github.com",
                subject: "[Mail] Build #12 已通过",
                preview: "你的工作流 Build 已在 macos-26 上成功运行，耗时 8 分 32 秒，产物 5.7 MB。",
                body: """
                你好 Mahiru,

                Mail 的构建工作流 Build 已成功运行。

                运行环境: macos-26
                工具链: Xcode 26.6 / iOS SDK 26
                产物: Mail-unsigned-ipa

                你现在可以下载这个 IPA, 用你自己的证书签名后安装到设备上。

                —— GitHub Actions
                """,
                date: now.addingTimeInterval(-6 * 60),
                isUnread: true,
                folder: .inbox,
                attachmentCount: 0,
                threadCount: 3
            ),
            MailMessage(
                account: .outlook,
                sender: "设计周报",
                senderAddress: "weekly@design.example.com",
                subject: "第 47 周：关于玻璃材质的三条经验",
                preview: "当背景本身有层次时，玻璃才会「透」得有意义；纯色背景下它只是一层模糊的灰。",
                body: """
                这周我们在浅色与深色两个模式下各测了 20 组配色, 有三条结论值得记下来。

                一、玻璃需要背景有层次。
                纯色底上的玻璃只是一层灰雾, 必须有内容在它下面流动, 折射才成立。

                二、文字不要在玻璃上做细体。
                玻璃会吃掉 1px 的笔画, 12pt 以下请至少用 medium 字重。

                三、动效要共享同一条曲线。
                每个元素各弹各的, 看起来就是廉价。
                """,
                date: now.addingTimeInterval(-42 * 60),
                isUnread: true,
                isFlagged: true,
                attachmentCount: 2,
                threadCount: 1
            ),
            MailMessage(
                account: .icloud,
                sender: "Apple",
                senderAddress: "no_reply@apple.com",
                subject: "你的订阅即将续期",
                preview: "iCloud+ 200GB 方案将于 3 天后自动续期，费用 ¥21.00 / 月。",
                body: """
                你的 iCloud+ 200GB 方案将于 3 天后自动续期。

                如需变更或取消, 请前往 设置 > Apple 账户 > 订阅。

                费用: ¥21.00 / 月
                下次扣款: 2026-12-01
                """,
                date: now.addingTimeInterval(-2 * 3600),
                isUnread: true
            ),
            MailMessage(
                account: .qq,
                sender: "陈默",
                senderAddress: "chenmo@qq.com",
                subject: "Re: 那个 IMAP 的坑",
                preview: "QQ 邮箱必须用授权码，不能用登录密码。开启之后记得把 IMAP 服务单独打开一次。",
                body: """
                QQ 邮箱必须用授权码, 不能用登录密码。

                顺序是: 设置 -> 账户 -> 开启 IMAP/SMTP 服务 -> 生成授权码。
                生成的这串 16 位字符就是密码。

                另外它默认只在 IMAP 里暴露「收件箱」和少数几个文件夹,
                其他要手动订阅, 别以为是拉取失败。
                """,
                date: now.addingTimeInterval(-5 * 3600),
                isFlagged: true,
                threadCount: 4
            ),
            MailMessage(
                account: .netease,
                sender: "网易邮箱团队",
                senderAddress: "service@mail.163.com",
                subject: "客户端授权密码已更新",
                preview: "你于今日修改了客户端授权密码，旧的授权密码已失效，请在各客户端重新登录。",
                body: """
                你于今日修改了客户端授权密码, 旧的授权密码已失效。

                请在各客户端重新登录, 或前往 设置 > POP3/SMTP/IMAP 重新生成。
                """,
                date: now.addingTimeInterval(-26 * 3600)
            ),
            MailMessage(
                account: .gmail,
                sender: "Fast Company",
                senderAddress: "newsletter@fastcompany.com",
                subject: "The design systems that survived 2026",
                preview: "Five teams explain why they deleted more components than they shipped this year.",
                body: """
                Five teams explain why they deleted more components than they shipped this year.

                The pattern is consistent: the systems that held up were the ones with fewer
                primitives and stricter tokens. Every team that grew past 200 components
                reported the same failure mode — nobody could find anything.
                """,
                date: now.addingTimeInterval(-28 * 3600),
                attachmentCount: 1
            ),
            MailMessage(
                account: .gmail,
                sender: "GitHub",
                senderAddress: "noreply@github.com",
                subject: "安全提醒：检测到新的 Personal Access Token",
                preview: "一个 classic token 被创建，权限范围包含 repo、workflow、delete_repo、admin:org。",
                body: """
                我们检测到你的账户下创建了一个新的 classic personal access token。

                权限范围:
                repo, workflow, delete_repo, admin:org, admin:enterprise, write:packages

                如果这不是你本人的操作, 请立即前往
                Settings > Developer settings > Personal access tokens 吊销该令牌。

                建议改用 fine-grained token, 只授权单个仓库。
                """,
                date: now.addingTimeInterval(-2 * 24 * 3600),
                isFlagged: true
            ),
            MailMessage(
                account: .outlook,
                sender: "林以宁",
                senderAddress: "yining.lin@example.com",
                subject: "周三的评审我挪到下午了",
                preview: "上午那个时间跟客户会对上了，改到 15:30 同一个会议室，议程不变。",
                body: """
                上午那个时间跟客户会对上了, 改到 15:30 同一个会议室, 议程不变。

                你之前提的那个「先做列表再做详情」的顺序我同意, 我们按这个走。

                另外附件里是我整理的问题清单, 一共 11 条, 前 3 条比较急。
                """,
                date: now.addingTimeInterval(-2 * 24 * 3600 - 3600),
                attachmentCount: 1
            ),
            MailMessage(
                account: .icloud,
                sender: "App Store",
                senderAddress: "no_reply@apple.com",
                subject: "收据：Mail Pro 年度订阅",
                preview: "感谢你的购买。订单号 MNX9K2P4，金额 ¥68.00。",
                body: "感谢你的购买。\n\n订单号: MNX9K2P4\n金额: ¥68.00\n付款方式: Apple Pay",
                date: now.addingTimeInterval(-3 * 24 * 3600),
                folder: .archive
            ),
            MailMessage(
                account: .qq,
                sender: "物业通知",
                senderAddress: "notice@property.example.com",
                subject: "本周六上午停水检修",
                preview: "11 月 29 日 09:00–12:00 全楼停水，请提前储水。",
                body: "11 月 29 日 09:00-12:00 全楼停水, 进行管道检修。请提前储水。",
                date: now.addingTimeInterval(-3 * 24 * 3600 - 7200),
                folder: .archive
            ),
            MailMessage(
                account: .gmail,
                sender: "我",
                senderAddress: "mahiru@gmail.com",
                subject: "Re: 关于订阅方案的想法",
                preview: "我觉得不要做订阅，一次性买断更符合这个产品的定位。",
                body: "我觉得不要做订阅, 一次性买断更符合这个产品的定位。\n\n而且订阅会逼着我们去设计一套「不做就亏」的功能, 那是反过来的。",
                date: now.addingTimeInterval(-4 * 3600),
                folder: .sent
            ),
            MailMessage(
                account: .outlook,
                sender: "我",
                senderAddress: "yining@outlook.com",
                subject: "会议纪要 11/26",
                preview: "结论：先把收信打通，界面后置。参会：我、林以宁、陈默。",
                body: "结论: 先把收信打通, 界面后置。\n\n参会: 我、林以宁、陈默\n下次: 12/03 15:30",
                date: now.addingTimeInterval(-30 * 3600),
                folder: .sent,
                attachmentCount: 1
            ),
            MailMessage(
                account: .netease,
                sender: "草稿",
                senderAddress: "me@163.com",
                subject: "关于邮箱迁移的说明（未写完）",
                preview: "各位同事，从下个月起我们统一迁移到新的邮件网关，具体步骤如下…",
                body: "各位同事, 从下个月起我们统一迁移到新的邮件网关, 具体步骤如下...",
                date: now.addingTimeInterval(-8 * 3600),
                folder: .drafts
            )
        ]
    }

    /// 只取收件箱。
    static var inbox: [MailMessage] {
        messages.filter { $0.folder == .inbox }
    }

    /// 某个文件夹里的邮件数。
    static func count(in folder: MailFolder, from list: [MailMessage]) -> Int {
        list.count { $0.folder == folder }
    }

    /// 已连接的账户列表。
    static var accounts: [AccountKind] {
        [.gmail, .outlook, .icloud, .qq, .netease]
    }
}
