import SwiftUI

@main
struct AFMChatApp: App {
    @State private var store = ConversationStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
        #if os(macOS)
        .defaultSize(width: 1100, height: 750)
        .windowResizability(.contentMinSize)
        #endif
    }
}
