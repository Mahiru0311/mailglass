import SwiftUI

/// 全局外壳状态。
///
/// 只用一处：进入邮件详情时把悬浮底栏收起来，退出时放回来。
/// 底栏是整个 TabView 的 overlay，不收起就会盖住详情页的底部操作条。
@MainActor
@Observable
final class ChromeState {
    var isImmersive = false
}

struct RootView: View {
    @State private var selection: AppTab = .inbox
    @State private var showCompose = false
    @State private var chrome = ChromeState()

    var body: some View {
        TabView(selection: $selection) {
            Tab(AppTab.inbox.title, systemImage: AppTab.inbox.selectedSymbol, value: AppTab.inbox) {
                InboxView()
                    .toolbarVisibility(.hidden, for: .tabBar)
            }

            Tab(AppTab.folders.title, systemImage: AppTab.folders.selectedSymbol, value: AppTab.folders) {
                FoldersView()
                    .toolbarVisibility(.hidden, for: .tabBar)
            }

            Tab(AppTab.settings.title, systemImage: AppTab.settings.selectedSymbol, value: AppTab.settings) {
                SettingsView()
                    .toolbarVisibility(.hidden, for: .tabBar)
            }
        }
        .overlay(alignment: .bottom) {
            if !chrome.isImmersive {
                GlassTabBar(selection: $selection) {
                    showCompose = true
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 4)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(Theme.Motion.spring, value: chrome.isImmersive)
        .tint(Theme.accent)
        .environment(chrome)
        .sensoryFeedback(.selection, trigger: selection)
        .fullScreenCover(isPresented: $showCompose) {
            ComposeView()
        }
    }
}
