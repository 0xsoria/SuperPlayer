import SwiftUI

struct SidebarView: View {
    @Environment(ConversationStore.self) private var store
    @State private var showingSettings = false

    var body: some View {
        List(selection: Binding(
            get: { store.activeConversation?.id },
            set: { id in
                if let id, let conv = store.conversations.first(where: { $0.id == id }) {
                    store.select(conv)
                }
            }
        )) {
            Section("Chats") {
                ForEach(store.conversations) { conversation in
                    ConversationRow(conversation: conversation)
                        .tag(conversation.id)
                }
                .onDelete { store.deleteConversations(at: $0) }
            }

            Section("Actions") {
                Button {
                    Task { await store.summarize() }
                } label: {
                    Label("Summarize Chat", systemImage: "text.quote")
                }
                .disabled(store.activeConversation?.messages.isEmpty ?? true || store.isGenerating)

                Button(role: .destructive) {
                    store.clearMessages()
                } label: {
                    Label("Clear Messages", systemImage: "trash")
                }
                .disabled(store.activeConversation?.messages.isEmpty ?? true || store.isGenerating)
            }
        }
        .navigationTitle("AFM Chat")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    store.newConversation()
                } label: {
                    Image(systemName: "square.and.pencil")
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
            }
        }
        .sheet(isPresented: $showingSettings) {
            if let conv = store.activeConversation {
                ModelSettingsView(settings: Binding(
                    get: { conv.settings },
                    set: { conv.settings = $0 }
                ), onApply: {
                    // Recreate session with new settings on next send
                    showingSettings = false
                })
            }
        }
    }
}

private struct ConversationRow: View {
    let conversation: Conversation

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(conversation.title)
                .font(.headline)
                .lineLimit(1)
            Text(conversation.preview)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 2)
    }
}
