import Foundation

@Observable
final class Conversation: Identifiable {
    let id: UUID
    var title: String
    var messages: [ChatMessage]
    var settings: ModelSettings
    let createdAt: Date

    init(id: UUID = UUID(), title: String = "New Chat", settings: ModelSettings = ModelSettings()) {
        self.id = id
        self.title = title
        self.messages = []
        self.settings = settings
        self.createdAt = Date()
    }

    var preview: String {
        messages.last(where: { $0.role == .assistant && !$0.isError })?.content.prefix(60).description ?? "No messages yet"
    }
}
