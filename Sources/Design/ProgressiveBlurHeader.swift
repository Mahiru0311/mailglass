import SwiftUI
import UIKit

// MARK: - 渐进式模糊背景

/// 顶栏背后的渐进模糊。
///
/// 关键在于**遮罩**：`UIVisualEffectView` 自带的材质是一整块不透明的圆角矩形，
/// 直接铺在列表上会出现一条硬边（就是之前那条"死黑边框"）。
/// 这里给材质层挂一层垂直 `CAGradientLayer` 遮罩，顶部 alpha = 1，
/// 到底部平滑衰减到 0，邮件卡片向上滚动时就会在顶栏下方**虚化消融**。
struct ProgressiveBlurBackdrop: UIViewRepresentable {
    /// 从底部往上多少 pt 之内完成 1 → 0 的衰减。
    var fadeHeight: CGFloat = 48
    /// 材质样式。`.systemChromeMaterial` 会跟随深浅色自动切换，
    /// 比硬编码 `.systemUltraThinMaterialDark` 更安全——后者在浅色模式下会压出一块灰。
    var style: UIBlurEffect.Style = .systemChromeMaterial

    func makeUIView(context: Context) -> ProgressiveBlurUIView {
        let view = ProgressiveBlurUIView()
        view.apply(fadeHeight: fadeHeight, style: style)
        return view
    }

    func updateUIView(_ uiView: ProgressiveBlurUIView, context: Context) {
        uiView.apply(fadeHeight: fadeHeight, style: style)
    }
}

/// 实际承载模糊与遮罩的视图。纯 UIKit，因为 `CAGradientLayer` 做遮罩
/// 比在 SwiftUI 里套 `Mask` 更省一层离屏渲染。
final class ProgressiveBlurUIView: UIView {

    private let blurView = UIVisualEffectView(effect: nil)
    private let maskLayer = CAGradientLayer()
    private var fadeHeight: CGFloat = 48
    /// `UIBlurEffect` 不暴露 `style`，只能自己记住上次用的是哪一档，
    /// 避免每次 update 都重设 effect（那会让材质重新淡入一次）。
    private var currentStyle: UIBlurEffect.Style?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        clipsToBounds = false

        blurView.isUserInteractionEnabled = false
        blurView.clipsToBounds = false
        addSubview(blurView)

        maskLayer.startPoint = CGPoint(x: 0.5, y: 0)
        maskLayer.endPoint = CGPoint(x: 0.5, y: 1)
        maskLayer.colors = [
            UIColor.white.cgColor,
            UIColor.white.cgColor,
            UIColor.white.withAlphaComponent(0.62).cgColor,
            UIColor.clear.cgColor
        ]
        blurView.layer.mask = maskLayer
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func apply(fadeHeight: CGFloat, style: UIBlurEffect.Style) {
        if self.fadeHeight != fadeHeight {
            self.fadeHeight = fadeHeight
            setNeedsLayout()
        }
        if currentStyle != style {
            currentStyle = style
            blurView.effect = UIBlurEffect(style: style)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        // 遮罩是动画层，重排时要把隐式动画关掉，否则旋转屏幕时模糊会"呼吸"一下。
        CATransaction.begin()
        CATransaction.setDisableActions(true)

        blurView.frame = bounds

        let height = max(bounds.height, 1)
        let fade = min(max(fadeHeight, 1), height)
        let solid = (height - fade) / height

        maskLayer.frame = CGRect(origin: .zero, size: bounds.size)
        maskLayer.locations = [
            0,
            NSNumber(value: solid * 0.72),
            NSNumber(value: solid),
            1
        ]

        CATransaction.commit()
    }
}

// MARK: - 顶栏容器

/// 渐进模糊顶栏。
///
/// 结构上分三层，顺序很重要：
/// 1. `ProgressiveBlurBackdrop` —— 材质本身，带垂直渐隐遮罩
/// 2. 一层 `systemBackground` 从 0.85 到 clear 的顶部渐变 —— 保证状态栏下方的文字可读
/// 3. 内容层（标题、按钮）
///
/// 背景整体向上 `ignoresSafeArea` 盖住状态栏，向下多铺 `extendsBelow`
/// 作为缓冲区，并 `allowsHitTesting(false)`，让卡片滚上来时在顶栏下方自然消失，
/// 而不是被一刀切断。
struct ProgressiveBlurHeader<Content: View>: View {
    var height: CGFloat
    var fadeHeight: CGFloat
    var extendsBelow: CGFloat
    private let content: Content

    init(
        height: CGFloat = Theme.Metric.headerHeight,
        fadeHeight: CGFloat = 44,
        extendsBelow: CGFloat = 20,
        @ViewBuilder content: () -> Content
    ) {
        self.height = height
        self.fadeHeight = fadeHeight
        self.extendsBelow = extendsBelow
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(alignment: .top) {
                ZStack(alignment: .top) {
                    ProgressiveBlurBackdrop(fadeHeight: fadeHeight)

                    LinearGradient(
                        colors: [
                            Color(uiColor: .systemBackground).opacity(0.85),
                            Color(uiColor: .systemBackground).opacity(0.34),
                            Color(uiColor: .systemBackground).opacity(0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .padding(.bottom, -extendsBelow)
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
            }
    }
}
