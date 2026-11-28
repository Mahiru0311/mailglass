import SwiftUI

// MARK: - 卡片容器

/// 统一的卡片外观：圆角 + 底色 + 一圈极淡描边。
struct GlassCard<Content: View>: View {
    private let padding: CGFloat
    private let content: Content

    init(padding: CGFloat = 14, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .fill(Theme.card)
            }
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .strokeBorder(Theme.cardStroke, lineWidth: 1)
            }
    }
}

// MARK: - 按压反馈

/// 卡片按下时的轻微回缩。比系统的 .plain 更有实体感，且不需要任何依赖。
struct PressableButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.975
    var pressedOpacity: Double = 0.94

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? pressedOpacity : 1)
            .animation(Theme.Motion.snappy, value: configuration.isPressed)
    }
}

// MARK: - 柔和双色渐变调色板

/// 莫兰迪色阶：低饱和，但压得够深，白字压上去仍然读得清。
///
/// 之前发件人头像直接取账户品牌色（纯红 / 纯蓝），一屏十几个高饱和圆点，
/// 视觉上吵得没法读信。这里换成灰调双色，靠**明度**区分而不是靠纯度。
enum SoftPalette {
    /// (左上, 右下) 双色。数值经过挑选：白字对比度都在 4:1 上下。
    static let duotones: [(Color, Color)] = [
        (Color(red: 0.72, green: 0.52, blue: 0.44), Color(red: 0.53, green: 0.34, blue: 0.29)), // 陶土
        (Color(red: 0.55, green: 0.63, blue: 0.72), Color(red: 0.36, green: 0.44, blue: 0.54)), // 雾蓝
        (Color(red: 0.62, green: 0.66, blue: 0.53), Color(red: 0.42, green: 0.47, blue: 0.34)), // 苔绿
        (Color(red: 0.66, green: 0.57, blue: 0.68), Color(red: 0.47, green: 0.38, blue: 0.50)), // 藕荷
        (Color(red: 0.72, green: 0.63, blue: 0.47), Color(red: 0.53, green: 0.44, blue: 0.30)), // 沙金
        (Color(red: 0.52, green: 0.62, blue: 0.63), Color(red: 0.33, green: 0.43, blue: 0.45)), // 青灰
        (Color(red: 0.70, green: 0.56, blue: 0.60), Color(red: 0.52, green: 0.37, blue: 0.42)), // 豆沙
        (Color(red: 0.50, green: 0.58, blue: 0.70), Color(red: 0.32, green: 0.39, blue: 0.52))  // 黛蓝
    ]

    /// 按名字取色。**不能用 `hashValue`**——Swift 的字符串哈希每次启动都变，
    /// 同一个发件人头像会在两次启动之间换颜色。这里用 FNV-1a，稳定。
    static func duotone(for seed: String) -> (Color, Color) {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in seed.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01b3
        }
        return duotones[Int(hash % UInt64(duotones.count))]
    }
}

// MARK: - 单字母头像（发件人）

/// 发件人头像：**单层**柔和双色渐变圆 + 首字。
///
/// 边缘只有一圈 1pt 的**内**高光（描在内侧，不外扩），所以不会像之前那样
/// 出现「渐变底 + 白描边圈」叠出来的双层边缘。
struct MonogramAvatar: View {
    let text: String
    let colors: [Color]
    var size: CGFloat = 40

    var body: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                Circle()
                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
            }
            .overlay {
                Text(text)
                    .font(.system(size: size * 0.38, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.16), radius: 1, y: 0.5)
            }
            .frame(width: size, height: size)
    }

    init(sender: String, size: CGFloat = 40) {
        let trimmed = sender.trimmingCharacters(in: .whitespacesAndNewlines)
        self.text = trimmed.first.map { String($0).uppercased() } ?? "?"
        let pair = SoftPalette.duotone(for: trimmed.lowercased())
        self.colors = [pair.0, pair.1]
        self.size = size
    }

    init(text: String, colors: [Color], size: CGFloat = 40) {
        self.text = text
        self.colors = colors
        self.size = size
    }
}

// MARK: - 语义图标徽章（服务商 / 文件夹）

/// 圆角方形渐变徽章 + 白色语义图标 + 1px 内高光。
///
/// 用法上替换掉原来的「单字母圆圈」：字母能表达的信息量为零，
/// 而信封 / 云朵 / 气泡一眼就知道是哪家邮箱。
struct SymbolBadge: View {
    let symbol: String
    let colors: [Color]
    var size: CGFloat = 34
    /// true = 圆形（账户头像），false = 圆角方形（功能图标）。
    var circular: Bool = false

    /// 圆形就是把圆角半径拉满的 squircle，省掉一套 if/else 的形状分支。
    private var shape: RoundedRectangle {
        RoundedRectangle(
            cornerRadius: circular ? size / 2 : size * 0.31,
            style: .continuous
        )
    }

    var body: some View {
        shape
            .fill(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                shape
                    .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
            }
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: size, height: size)
    }
}

// MARK: - 呈现层配色

extension AccountKind {
    /// 服务商徽章的柔和双色渐变（品牌色降饱和，不做彩虹渐变）。
    var badgeColors: [Color] {
        switch self {
        case .gmail:
            return [Color(red: 0.91, green: 0.47, blue: 0.38), Color(red: 0.76, green: 0.25, blue: 0.22)]
        case .outlook:
            return [Color(red: 0.34, green: 0.60, blue: 0.93), Color(red: 0.16, green: 0.36, blue: 0.70)]
        case .icloud:
            return [Color(red: 0.46, green: 0.72, blue: 0.94), Color(red: 0.23, green: 0.48, blue: 0.79)]
        case .qq:
            return [Color(red: 0.36, green: 0.72, blue: 0.80), Color(red: 0.13, green: 0.44, blue: 0.62)]
        case .netease:
            return [Color(red: 0.89, green: 0.51, blue: 0.47), Color(red: 0.69, green: 0.26, blue: 0.26)]
        case .custom:
            return [Color(red: 0.55, green: 0.58, blue: 0.65), Color(red: 0.36, green: 0.39, blue: 0.46)]
        }
    }
}

extension MailFolder {
    /// 文件夹图标的柔和双色。
    var badgeColors: [Color] {
        switch self {
        case .inbox:
            return [Color(red: 0.34, green: 0.60, blue: 0.93), Color(red: 0.18, green: 0.40, blue: 0.72)]
        case .flagged:
            return [Color(red: 0.95, green: 0.68, blue: 0.34), Color(red: 0.80, green: 0.48, blue: 0.16)]
        case .drafts:
            return [Color(red: 0.55, green: 0.58, blue: 0.65), Color(red: 0.36, green: 0.39, blue: 0.46)]
        case .sent:
            return [Color(red: 0.44, green: 0.72, blue: 0.53), Color(red: 0.24, green: 0.50, blue: 0.34)]
        case .archive:
            return [Color(red: 0.52, green: 0.53, blue: 0.78), Color(red: 0.34, green: 0.34, blue: 0.60)]
        case .junk:
            return [Color(red: 0.78, green: 0.58, blue: 0.36), Color(red: 0.60, green: 0.40, blue: 0.20)]
        case .trash:
            return [Color(red: 0.82, green: 0.44, blue: 0.44), Color(red: 0.62, green: 0.26, blue: 0.28)]
        }
    }
}

// MARK: - 分区标题

struct SectionHeader: View {
    let title: String
    var detail: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            if let detail = detail {
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 4)
    }
}

// MARK: - 页面背景

/// 纯语义底色。不放渐变、不铺色块——
/// 玻璃和卡片需要的是一个安静的底，不是另一个抢戏的元素。
struct CanvasBackground: View {
    var body: some View {
        Theme.canvas
            .ignoresSafeArea()
    }
}

// MARK: - 分离线

struct HairLine: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.06))
            .frame(height: 0.5)
    }
}

// MARK: - 小标签

struct TinyTag: View {
    let text: String
    var symbol: String? = nil
    var tint: Color = .secondary

    var body: some View {
        HStack(spacing: 3) {
            if let symbol = symbol {
                Image(systemName: symbol)
                    .font(.system(size: 8, weight: .bold))
            }
            Text(text)
                .font(.system(size: 10, weight: .semibold))
                .monospacedDigit()
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(tint.opacity(0.12))
        }
    }
}

// MARK: - 主按钮

/// 唯一的主按钮样式：靛蓝底 + 纯白字。深色模式下也不会变成白块。
struct PrimaryButtonLabel: View {
    let title: String
    var enabled: Bool = true

    var body: some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(enabled ? Theme.onAccent : Color.secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background {
                RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
                    .fill(enabled ? AnyShapeStyle(accentFill) : AnyShapeStyle(Theme.disabledFill))
            }
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.field, style: .continuous)
                    .strokeBorder(Color.white.opacity(enabled ? 0.16 : 0), lineWidth: 1)
            }
    }

    private var accentFill: LinearGradient {
        LinearGradient(
            colors: [Theme.accent, Theme.accentDeep],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
