import SwiftUI

/// 设计令牌。
///
/// 色彩策略：**近乎单色**。界面只用系统语义色做底，加一种强调色（墨黑）和一种信号色（铜）。
/// 只有一个颜色在说话，界面才不会显得吵——这是"不臃肿"的第一层含义。
///
/// 刻意使用 computed property 而不是 `static let`，避免 Swift 6 严格并发下
/// 对非 Sendable 全局状态的检查。
enum Theme {

    // MARK: - 颜色

    /// 墨色。跟随系统深浅色：浅色模式近黑，深色模式近白。
    /// 用在悬浮按钮、主按钮、选中态上——单色比彩色更耐看，也不会过时。
    static var ink: Color {
        Color(uiColor: .label)
    }

    /// 强调色就是墨色。保留这个名字，是为了将来想换强调色时只改一处。
    static var accent: Color {
        ink
    }

    /// 信号色：未读点、角标、星标。整屏只有它一个高饱和色，所以看得见。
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

    /// 中性填充：图标底、标签底。
    static var subtleFill: Color {
        Color.primary.opacity(0.055)
    }

    // MARK: - 圆角

    enum Radius {
        static let card: CGFloat = 20
        static let chip: CGFloat = 13
        static let field: CGFloat = 15
    }

    // MARK: - 间距

    enum Spacing {
        static let page: CGFloat = 16
        static let row: CGFloat = 10
        static let section: CGFloat = 26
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
