import SwiftUI

/// 设计令牌。
///
/// 这里修的是一个真实存在的 Bug：之前 `Theme.accent` 取的是 `Color(uiColor: .label)`，
/// 而 `.label` 在深色模式下**就是白色**。于是所有「accnt 填充 + 白字」的按钮
/// （写邮件、下一步、开始使用、服务商选中胶囊、左下角筛选圆钮）全部变成纯白死块。
///
/// 现在的规矩只有一条，写死在注释里：
/// - **强调色只用来填充，并且永远配 `Theme.onAccent`（纯白）作前景。**
/// - **`.primary` / `.label` / `.white` 永远不许单独当背景填充色。**
enum Theme {

    // MARK: - 强调色

    /// 品牌靛蓝 #4F7DF3。固定值，**不随深浅色翻转**——它必须在两种模式下都是同一种蓝，
    /// 否则深色模式下白色前景又会失去对比。
    static var accent: Color {
        Color(red: 0.310, green: 0.490, blue: 0.953)
    }

    /// 强调色上的前景色。与 `accent` 成对出现，永远是白的。
    static var onAccent: Color {
        .white
    }

    /// 强调色的极淡版本：选中背景、图标底、提示块。
    static var accentWash: Color {
        accent.opacity(0.13)
    }

    /// 深一档的靛蓝，给渐变用（按钮按下态、FAB 的第二色）。
    static var accentDeep: Color {
        Color(red: 0.243, green: 0.396, blue: 0.847)
    }

    // MARK: - 语义色

    /// 信号色：未读点、角标。全站唯一的暖色高饱和，所以看得见。
    static var signal: Color {
        Color(red: 0.78, green: 0.42, blue: 0.17)
    }

    /// 页面底色。
    static var canvas: Color {
        Color(uiColor: .systemGroupedBackground)
    }

    /// 卡片底色。
    static var card: Color {
        Color(uiColor: .secondarySystemGroupedBackground)
    }

    /// 卡片描边：极淡的一圈，让白卡片在灰底上不会糊成一片。
    static var cardStroke: Color {
        Color.primary.opacity(0.055)
    }

    /// 中性填充：图标底、标签底。**不透明**，不依赖前景色反转。
    static var subtleFill: Color {
        Color.primary.opacity(0.06)
    }

    /// 毛玻璃描边。
    /// 深色模式是白色 12%（就是需求里那根 0.5pt 的亮边），浅色模式是黑色 7%——
    /// 浅色下用白描边等于没画。
    static var glassStroke: Color {
        Color(uiColor: UIColor { trait in
            if trait.userInterfaceStyle == .dark {
                return UIColor.white.withAlphaComponent(0.12)
            } else {
                return UIColor.black.withAlphaComponent(0.07)
            }
        })
    }

    /// 禁用态填充：一行浅灰，配 `.tertiary` 文字。不再用「灰底 + 白字」。
    static var disabledFill: Color {
        Color.primary.opacity(0.07)
    }

    // MARK: - 圆角

    enum Radius {
        static let card: CGFloat = 22
        static let field: CGFloat = 16
        static let chip: CGFloat = 13
        static let panel: CGFloat = 24
    }

    // MARK: - 间距

    enum Spacing {
        static let page: CGFloat = 16
        static let row: CGFloat = 10
        static let section: CGFloat = 26
        /// 悬浮底栏占用的高度 + 呼吸位。所有滚动页底部都留这么多。
        static let tabBarClearance: CGFloat = 108
    }

    // MARK: - 尺寸

    enum Metric {
        static let headerHeight: CGFloat = 56
        static let tabBarHeight: CGFloat = 52
        static let fabSize: CGFloat = 52
    }

    // MARK: - 动效

    /// 全站只用这三条曲线。
    /// damping 刻意调高（0.86 以上），弹跳越少越显得克制——
    /// 过度回弹是"演示动画"，不是产品动画。
    enum Motion {
        static var spring: Animation {
            .spring(response: 0.34, dampingFraction: 0.88)
        }
        static var snappy: Animation {
            .spring(response: 0.22, dampingFraction: 0.90)
        }
        static var gentle: Animation {
            .spring(response: 0.48, dampingFraction: 0.92)
        }
    }
}
