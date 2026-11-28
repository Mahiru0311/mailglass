import SwiftUI

/// 设计令牌。
///
/// 所有颜色 / 圆角 / 动效曲线集中在这里，改一处全局生效。
/// 刻意使用 computed property 而不是 `static let`，避免 Swift 6 严格并发下
/// 对非 Sendable 类型的全局可变状态检查。
enum Theme {

    // MARK: - 颜色

    /// 主强调色：偏冷的靛蓝，浅色与深色模式下都不刺眼。
    static var accent: Color {
        Color(red: 0.36, green: 0.40, blue: 0.96)
    }

    /// 未读指示点。
    static var unread: Color {
        Color(red: 0.30, green: 0.47, blue: 1.0)
    }

    /// 页面底色。
    static var canvas: Color {
        Color(uiColor: .systemGroupedBackground)
    }

    /// 卡片底色。
    static var card: Color {
        Color(uiColor: .secondarySystemGroupedBackground)
    }

    // MARK: - 尺寸

    static let cardRadius: CGFloat = 22
    static let chipRadius: CGFloat = 16
    static let pagePadding: CGFloat = 16

    // MARK: - 动效

    /// 主转场曲线：所有元素共用同一条弹簧，观感才整齐。
    static var spring: Animation {
        .spring(response: 0.42, dampingFraction: 0.78)
    }

    /// 轻量反馈曲线，用于点击、切换等高频交互。
    static var snappy: Animation {
        .spring(response: 0.26, dampingFraction: 0.86)
    }
}
