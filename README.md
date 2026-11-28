# Mail

一个跑在 iOS 26 上的邮件客户端：一个收件箱收所有邮箱，界面是原生 Liquid Glass。

## 为什么做这个

手机里装四个邮箱 App 是件很蠢的事。商店里的替代品要么订阅收费，要么只肯连自家的服务器。
Mail 的做法是把协议层交给开源引擎，界面完全自己写——这样"能不能加某个邮箱"取决于协议，而不是取决于厂商。

## 技术选型

| 层 | 选择 | 理由 |
| --- | --- | --- |
| 协议引擎 | [SwiftMail](https://github.com/Cocoanetics/SwiftMail) 1.18.0（BSD-2-Clause） | 纯 Swift，覆盖 IMAP4rev1 / IDLE / QRESYNC / MOVE / SPECIAL-USE / XOAUTH2，Gmail 与 iCloud 的能力差异它已经处理好了 |
| 界面 | SwiftUI + Liquid Glass | 动效和材质全部原生，不引第三方 UI 库 |
| 工程文件 | XcodeGen（`project.yml`） | `.xcodeproj` 不入库，避免多人协作时的合并冲突 |
| 构建 | GitHub Actions `macos-26` | 云端出 **unsigned IPA**，在自己设备上用证书签名安装 |
| 最低版本 | iOS 26.0 | 解锁 Liquid Glass；SwiftMail 本身只要求 18.0 |

> **依赖为什么要锁 revision 而不是版本号**：SwiftMail 内部把 `swift-nio-imap` 钉在一个
> commit 上（等上游合入缓冲区大小的修复）。而 SPM 有条硬规则——用版本号引入的包，
> 不允许再依赖 revision / branch 形式的包，否则报
> `required using a stable-version but depends on an unstable-version package`。
> 所以本项目用 `revision: 3b09f6e…`（即 1.18.0 这个 tag 指向的提交）引入，锁死 SHA 依然完全可复现。

## 本地构建

```bash
brew install xcodegen
xcodegen generate
open Mail.xcodeproj
```

## 云端构建

推送到 `main` 或开 PR 即自动触发：

1. 选中 runner 上最新的 Xcode
2. `xcodegen generate` 生成工程
3. `xcodebuild` 关闭签名编译 Release
4. 打包成 `Mail-unsigned.ipa`
5. 作为 artifact 上传，保留 14 天

下载 IPA 后用你自己的证书签名安装即可。仓库里不放任何签名密钥。

## 设计取舍

界面刻意做减法，几条硬规则：

- **三标签**：收件箱 / 文件夹 / 设置。账户管理不是高频动作，放设置里，不占底栏。
- **一个强调色**：品牌靛蓝 `#4F7DF3` 固定不随深浅色翻转，永远配纯白前景；信号色只用铜色
  （未读点、角标）。**任何 `.primary` / `.white` 都不许单独当背景填充**——那正是深色模式下
  「白底白字死块」的成因。
- **收件箱默认「全部」**：一个列表看完所有邮箱。左上角账户徽章点开才切到单个账户——
  不做横向筛选条，也不做左右滑动切页。
- **渐进模糊顶栏**：`UIVisualEffectView` + `CAGradientLayer` 垂直遮罩，顶栏向下列表多铺 20pt
  缓冲区，邮件滚上来是虚化消融，不是被硬切一刀。
- **动效克制**：全站只有三条弹簧曲线，damping 都在 0.86 以上。弹跳越少越耐看。

## 进度

- [x] **M0** 工程骨架 + CI 流水线跑通
- [x] **M1** 完整界面外壳（收件箱 / 文件夹 / 阅读 / 写信 / 设置 / 添加账户，无真实功能）
- [x] **M1.1** 视觉重构：修深色模式白块、渐进模糊顶栏、渐变图标徽章、悬浮底栏收紧
- [ ] **M2** IMAP 收信 + 服务商预设 + 自动发现
- [ ] **M3** 读信 + 统一收件箱 + MIME / 附件
- [ ] **M4** SMTP 发信 + 草稿 + 回复转发
- [ ] **M5** 动效与质感打磨
- [ ] **M6** IDLE 推送 + 后台拉取 + Face ID

## 协作约定

每个改动一个 `feat/*` 分支 → 开 PR → Actions 自动构建出 IPA → 确认后合并 `main` → 打 tag。
出问题就 revert 那个 merge commit，或检出上一个 tag 重新构建。

## 第三方

协议引擎 SwiftMail 以 BSD-2-Clause 许可使用，版权归其作者所有。
