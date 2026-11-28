import SwiftUI

@main
struct MailApp: App {
    @State private var store = MailStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
        }
    }
}
