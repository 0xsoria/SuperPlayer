import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isUser { Spacer(minLength: 60) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                bubbleContent
                if message.isStreaming {
                    HStack(spacing: 4) {
                        ForEach(0..<3, id: \.self) { i in
                            Circle()
                                .frame(width: 6, height: 6)
                                .foregroundStyle(.secondary)
                                .opacity(0.6)
                        }
                    }
                    .padding(.leading, isUser ? 0 : 4)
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
            .foregroundStyle(bubbleForeground)
            .clipShape(BubbleShape(isUser: isUser))
            .overlay(
                BubbleShape(isUser: isUser)
                    .stroke(message.isError ? Color.red.opacity(0.3) : Color.clear, lineWidth: 1)
            )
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

    private var bubbleForeground: HierarchicalShapeStyle {
        isUser && !message.isError ? .primary : .primary
    }
}

private struct BubbleShape: Shape {
    let isUser: Bool
    let cornerRadius: CGFloat = 18
    let tailRadius: CGFloat = 6

    func path(in rect: CGRect) -> Path {
        let r = min(cornerRadius, rect.height / 2)
        var path = Path()

        if isUser {
            path.addRoundedRect(in: rect, cornerSize: CGSize(width: r, height: r))
        } else {
            path.addRoundedRect(in: rect, cornerSize: CGSize(width: r, height: r))
        }
        return path
    }
}
