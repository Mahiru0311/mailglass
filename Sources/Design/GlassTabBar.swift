import SwiftUI

/// 底部标签。
enum AppTab: String, CaseIterable, Identifiable {
    case inbox
    case folders
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .inbox: return "收件箱"
        case .folders: return "文件夹"
        case .settings: return "设置"
        }
    }

    /// 未选中：描边图标。选中：填充图标。
    /// 两套图标必须同源（同一 glyph 的 line / fill 版本），否则切换时会"跳字形"。
    var symbol: String {
        switch self {
        case .inbox: return "tray"
        case .folders: return "folder"
        case .settings: return "gearshape"
        }
    }

    var selectedSymbol: String {
        switch self {
        case .inbox: return "tray.fill"
        case .folders: return "folder.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

/// 悬浮底栏。
///
/// 为什么不用 FabBar：它内部把高度和材质写死在 `Constants` 里，也不暴露任何
/// 样式参数，没法做到"更薄、更通透、0.5pt 描边"。这里用原生 `glassEffect`
/// 自己搭，尺寸和描边完全可控，同时去掉了一个依赖。
struct GlassTabBar: View {
    @Binding var selection: AppTab
    var onCompose: () -> Void

    @Namespace private var indicator

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 2) {
                ForEach(AppTab.allCases) { tab in
                    tabButton(tab)
                }
            }
            .padding(5)
            .glassEffect(.regular.interactive(), in: .capsule)
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Theme.glassStroke, lineWidth: 0.5)
            }

            composeButton
        }
        .shadow(color: .black.opacity(0.16), radius: 18, y: 8)
    }

    // MARK: - 标签

    private func tabButton(_ tab: AppTab) -> some View {
        let isSelected = selection == tab

        return Button {
            guard !isSelected else { return }
            withAnimation(Theme.Motion.snappy) {
                selection = tab
            }
        } label: {
            VStack(spacing: 2) {
                Image(systemName: isSelected ? tab.selectedSymbol : tab.symbol)
                    .font(.system(size: 19, weight: .medium))
                    .symbolEffect(.bounce, value: isSelected)
                    .frame(height: 22)

                Text(tab.title)
                    .font(.system(size: 9.5, weight: .semibold))
            }
            .foregroundStyle(isSelected ? Theme.accent : Color.secondary)
            .frame(width: 60, height: 42)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.accentWash)
                        .matchedGeometryEffect(id: "tab.indicator", in: indicator)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    // MARK: - 写邮件

    private var composeButton: some View {
        Button(action: onCompose) {
            Image(systemName: "square.and.pencil")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Metric.fabSize, height: Theme.Metric.fabSize)
                .background {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Theme.accent, Theme.accentDeep],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    Circle()
                        .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                }
        }
        .buttonStyle(PressableButtonStyle(scale: 0.92))
        .accessibilityLabel("写邮件")
    }
}
