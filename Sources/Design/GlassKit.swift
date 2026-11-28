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

// MARK: - 头像

/// 账户头像：**单层**实心圆 + 首字。
///
/// 之前那版用了"渐变底 + 白色描边圈 + 缩进叠放"，视觉上会形成两层边缘，
/// 叠在一起就糊成一团。现在只有一个圆，边缘永远干净。
struct InitialBadge: View {
    let text: String
    let tint: Color
    var size: CGFloat = 38

    var body: some View {
        Circle()
            .fill(tint)
            .frame(width: size, height: size)
            .overlay {
                Text(text)
                    .font(.system(size: size * 0.40, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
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
            .frame(height: 1)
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
