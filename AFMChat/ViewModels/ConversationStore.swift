import Foundation
import FoundationModels

@MainActor
@Observable
final class ConversationStore {
    var conversations: [Conversation] = []
    var activeConversation: Conversation?
    var isGenerating: Bool = false

    private var activeSessions: [UUID: LanguageModelSession] = [:]

    init() {
        let initial = Conversation(title: "New Chat")
        conversations = [initial]
        activeConversation = initial
    }

    func newConversation() {
        let conv = Conversation()
        conversations.insert(conv, at: 0)
        activeConversation = conv
    }

    func select(_ conversation: Conversation) {
        activeConversation = conversation
    }

    func deleteConversations(at offsets: IndexSet) {
        for index in offsets {
            let conv = conversations[index]
            activeSessions.removeValue(forKey: conv.id)
            if activeConversation?.id == conv.id {
                activeConversation = nil
            }
        }
        conversations.remove(atOffsets: offsets)
        if activeConversation == nil {
            activeConversation = conversations.first
        }
    }

    func sendMessage(_ text: String) async {
        guard let conversation = activeConversation, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        let userMessage = ChatMessage(role: .user, content: text)
        conversation.messages.append(userMessage)

        if conversation.title == "New Chat" && !text.isEmpty {
            conversation.title = String(text.prefix(40))
        }

        let session = session(for: conversation)
        isGenerating = true

        var assistantMessage = ChatMessage(role: .assistant, content: "", isStreaming: true)
        conversation.messages.append(assistantMessage)
        let assistantIndex = conversation.messages.count - 1

        do {
            let options = buildOptions(from: conversation.settings)
            let countBefore = session.transcript.count
            let stream = session.streamResponse(to: text, options: options)
            for try await partial in stream {
                conversation.messages[assistantIndex].content = partial.content
            }
            conversation.messages[assistantIndex].isStreaming = false
            conversation.messages[assistantIndex].transcriptEntries = session.transcript
                .dropFirst(countBefore)
                .map(transcriptEntryDescription)
        } catch {
            conversation.messages[assistantIndex].content = error.localizedDescription
            conversation.messages[assistantIndex].isStreaming = false
            conversation.messages[assistantIndex].isError = true
        }

        isGenerating = false
    }

    func summarize() async {
        guard let conversation = activeConversation, !conversation.messages.isEmpty else { return }

        let chatText = conversation.messages
            .filter { !$0.isError }
            .map { "\($0.role == .user ? "User" : "Assistant"): \($0.content)" }
            .joined(separator: "\n")

        let prompt = "Please summarize the following conversation in a concise paragraph:\n\n\(chatText)"
        let summaryConv = Conversation(title: "Summary: \(conversation.title)")
        conversations.insert(summaryConv, at: 0)
        activeConversation = summaryConv

        await sendMessage(prompt)
    }

    func clearMessages() {
        guard let conversation = activeConversation else { return }
        conversation.messages = []
        activeSessions.removeValue(forKey: conversation.id)
    }

    private func session(for conversation: Conversation) -> LanguageModelSession {
        if let existing = activeSessions[conversation.id] {
            return existing
        }
        let instructions = conversation.settings.systemInstructions.isEmpty
            ? nil
            : conversation.settings.systemInstructions
        let newSession = LanguageModelSession(instructions: instructions ?? "You are a helpful assistant.")
        activeSessions[conversation.id] = newSession
        return newSession
    }

    private func buildOptions(from settings: ModelSettings) -> GenerationOptions {
        let sampling: GenerationOptions.SamplingMode
        switch settings.samplingMode {
        case .greedy:
            sampling = .greedy
        case .randomTop:
            sampling = .random(top: settings.top, seed: settings.useSeed ? settings.seed : nil)
        case .randomProbabilityThreshold:
            sampling = .random(probabilityThreshold: settings.probabilityThreshold, seed: settings.useSeed ? settings.seed : nil)
        }
        return GenerationOptions(
            samplingMode: sampling,
            temperature: settings.useTemperature ? settings.temperature : nil,
            maximumResponseTokens: settings.useMaxTokens ? settings.maximumResponseTokens : nil
        )
    }

    private func transcriptEntryDescription(_ entry: Transcript.Entry) -> String {
        switch entry {
        case .instructions(let i):
            return "▶ Instructions\n\(i)"
        case .prompt(let p):
            return "▶ Prompt\n\(p)"
        case .response(let r):
            return "◀ Response\n\(r)"
        case .toolCalls(let tc):
            return "⚙ Tool Calls\n\(tc)"
        case .toolOutput(let o):
            return "⚙ Tool Output\n\(o)"
        case .reasoning(let r):
            return "💭 Reasoning\n\(r)"
        @unknown default:
            return String(describing: entry)
        }
    }
}
