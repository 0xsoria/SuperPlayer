import SwiftUI
import FoundationModels

struct ContentView: View {
    @Environment(ConversationStore.self) private var store
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    var body: some View {
        Group {
            if #available(iOS 18.1, macOS 15.1, *) {
                switch SystemLanguageModel.default.availability {
                case .available:
                    splitView
                case .unavailable(let reason):
                    unavailableView(reason: reason)
                @unknown default:
                    unavailableView(reason: .deviceNotEligible)
                }
            } else {
                Text("Apple Foundation Models requires iOS 18.1 or macOS 15.1 or later.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .padding()
            }
        }
    }

    @available(iOS 18.1, macOS 15.1, *)
    private var splitView: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView()
        } detail: {
            if let conversation = store.activeConversation {
                ChatView(conversation: conversation)
            } else {
                placeholderView
            }
        }
        .navigationSplitViewStyle(.balanced)
    }

    private var placeholderView: some View {
        VStack(spacing: 16) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)
            Text("Select or start a conversation")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
    }

    @available(iOS 18.1, macOS 15.1, *)
    private func unavailableView(reason: SystemLanguageModel.Availability.UnavailableReason) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "brain.filled.head.profile")
                .font(.system(size: 64))
                .foregroundStyle(.orange)
            Text("Foundation Model Unavailable")
                .font(.title2.bold())
            Text(reason.localizedDescription)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}
