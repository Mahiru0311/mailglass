import SwiftUI

struct RootView: View {
    @State private var selection: AppTab = .inbox

    var body: some View {
        TabView(selection: $selection) {
            Tab("收件箱", systemImage: "tray.full.fill", value: AppTab.inbox) {
                InboxView()
            }
            Tab("账户", systemImage: "at.circle.fill", value: AppTab.accounts) {
                AccountsView()
            }
            Tab("设置", systemImage: "gearshape.fill", value: AppTab.settings) {
                SettingsView()
            }
        }
        .tint(Theme.accent)
    }
}

enum AppTab: Hashable {
    case inbox
    case accounts
    case settings
}

#Preview {
    RootView()
}
