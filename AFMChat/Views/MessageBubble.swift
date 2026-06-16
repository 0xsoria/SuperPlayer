import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage
    @State private var transcriptExpanded = false

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isUser { Spacer(minLength: 60) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 6) {
                bubbleContent

                if message.isStreaming {
                    HStack(spacing: 4) {
                        ForEach(0..<3, id: \.self) { _ in
                            Circle()
                                .frame(width: 6, height: 6)
                                .foregroundStyle(.secondary)
                                .opacity(0.6)
                        }
                    }
                    .padding(.leading, isUser ? 0 : 4)
                }

                if !isUser && !message.transcriptEntries.isEmpty {
                    transcriptDisclosure
                }
            }

            if !isUser { Spacer(minLength: 60) }
        }
    }

    private var bubbleContent: some View {
        Text(message.content.isEmpty && message.isStreaming ? " " : message.content)
            .textSelection(.enabled)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(bubbleBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(message.isError ? Color.red.opacity(0.3) : Color.clear, lineWidth: 1)
            )
    }

    private var transcriptDisclosure: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    transcriptExpanded.toggle()
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: transcriptExpanded ? "chevron.down" : "chevron.right")
                        .font(.caption2.bold())
                    Text("Transcript")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)

            if transcriptExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(message.transcriptEntries.indices, id: \.self) { i in
                        Text(message.transcriptEntries[i])
                            .font(.caption)
                            .monospaced()
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(.secondary.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.top, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    @ViewBuilder
    private var bubbleBackground: some View {
        if message.isError {
            Color.red.opacity(0.12)
        } else if isUser {
            Color.accentColor
        } else {
            Color.secondary.opacity(0.15)
        }
    }
}
