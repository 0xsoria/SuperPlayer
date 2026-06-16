import SwiftUI

struct ChatView: View {
    @Environment(ConversationStore.self) private var store
    let conversation: Conversation
    @State private var inputText = ""
    @State private var scrollProxy: ScrollViewProxy? = nil

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(conversation.messages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                        }
                        Color.clear
                            .frame(height: 1)
                            .id("bottom")
                    }
                    .padding()
                }
                .onAppear { scrollProxy = proxy }
                .onChange(of: conversation.messages.count) {
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: conversation.messages.last?.content) {
                    scrollToBottom(proxy: proxy)
                }
            }

            Divider()
            ChatInputView(inputText: $inputText, onSend: sendMessage)
                .disabled(store.isGenerating)
        }
        .navigationTitle(conversation.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        inputText = ""
        Task { await store.sendMessage(text) }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo("bottom", anchor: .bottom)
        }
    }
}
