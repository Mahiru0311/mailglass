import SwiftUI
import FabBar

struct RootView: View {
    @State private var selection: AppTab = .inbox
    @State private var showCompose = false

    var body: some View {
        TabView(selection: $selection) {
            Tab("收件箱", systemImage: "tray.full.fill", value: AppTab.inbox) {
                InboxView()
                    .fabBarSafeAreaPadding()
                    .toolbarVisibility(.hidden, for: .tabBar)
            }

            Tab("文件夹", systemImage: "folder.fill", value: AppTab.folders) {
                FoldersView()
                    .fabBarSafeAreaPadding()
                    .toolbarVisibility(.hidden, for: .tabBar)
            }

            Tab("设置", systemImage: "gearshape.fill", value: AppTab.settings) {
                SettingsView()
                    .fabBarSafeAreaPadding()
                    .toolbarVisibility(.hidden, for: .tabBar)
            }
        }
        // 社区项目 FabBar：iOS 26 液态玻璃底栏 + 居中悬浮主操作按钮。
        //
        // 只用三个标签。账户管理不是高频动作，把它放进来只会挤占底栏——
        // 它现在在「设置」里，那才是它该待的地方。
        // 底栏中间那颗是写邮件，不是搜索：搜索在收件箱的导航栏里，随时可及。
        .fabBar(
            selection: $selection,
            tabs: [
                FabBarTab(value: AppTab.inbox, title: "收件箱", systemImage: "tray.full.fill"),
                FabBarTab(value: AppTab.folders, title: "文件夹", systemImage: "folder.fill"),
                FabBarTab(value: AppTab.settings, title: "设置", systemImage: "gearshape.fill")
            ],
            action: FabBarAction(systemImage: "square.and.pencil", accessibilityLabel: "写邮件") {
                showCompose = true
            }
        )
        .tint(Theme.accent)
        .sensoryFeedback(.selection, trigger: selection)
        .fullScreenCover(isPresented: $showCompose) {
            ComposeView()
        }
    }
}

enum AppTab: Hashable {
    case inbox
    case folders
    case settings
}
