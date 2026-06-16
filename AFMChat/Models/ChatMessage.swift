import Foundation

struct ChatMessage: Identifiable, Sendable {
    let id: UUID
    let role: Role
    var content: String
    var isStreaming: Bool
    var isError: Bool
    var transcriptEntries: [String]

    init(id: UUID = UUID(), role: Role, content: String, isStreaming: Bool = false, isError: Bool = false, transcriptEntries: [String] = []) {
        self.id = id
        self.role = role
        self.content = content
        self.isStreaming = isStreaming
        self.isError = isError
        self.transcriptEntries = transcriptEntries
    }

    enum Role: Sendable {
        case user, assistant
    }
}
