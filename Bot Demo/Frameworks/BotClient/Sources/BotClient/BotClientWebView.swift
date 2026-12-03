import SwiftUI
import WebKit

// MARK: - View

public struct BotClient: View {

    public let apiKey: String
    public let bottomInset: CGFloat

    private var messenger: BotClientMessenger
    private var onChatVisibilityChange: ((Bool) -> Void)?

    public init(
        apiKey: String,
        messenger: BotClientMessenger,
        bottomInset: CGFloat = 0,
        onChatVisibilityChange: ((Bool) -> Void)? = nil
    ) {
        self.apiKey = apiKey
        self.messenger = messenger
        self.bottomInset = bottomInset
        self.onChatVisibilityChange = onChatVisibilityChange
    }

    @State private var isChatVisible = false
    @State private var unreadCount = 0
    @State private var promptText = ""
    @State private var speechRecognizer = SpeechRecognizer()

    private var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }

    public var body: some View {
        VStack(spacing: 0) {
            if isChatVisible {
                chatContent
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            inputRow
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .background {
            if !isPreview {
                BotClientWebView(apiKey: apiKey, messenger: messenger)
                    .opacity(0)
                    .allowsHitTesting(false)
            }
        }
        .animation(.spring(duration: 0.35), value: isChatVisible)
        .animation(.spring(duration: 0.3), value: unreadCount)
        .onChange(of: isChatVisible) { _, newValue in
            onChatVisibilityChange?(newValue)
            if newValue { unreadCount = 0 }
        }
        .onChange(of: messenger.conversation.count) { oldCount, newCount in
            guard newCount > oldCount, !isChatVisible else { return }
            if messenger.conversation.last?.speaker == .bot {
                unreadCount += 1
            }
        }
    }

    private var chatContent: some View {
        VStack(spacing: 10) {
            BotClientChatView(messenger: messenger)
            botThoughts
            userActionChoices
        }
        .frame(maxHeight: 280)
    }

    private var inputRow: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if isChatVisible {
                promptCapsule
                    .transition(
                        .scale(scale: 0.05, anchor: UnitPoint(x: 1, y: 0.5))
                        .combined(with: .opacity)
                    )
            } else {
                Spacer()
            }
            Button {
                if isChatVisible && speechRecognizer.isRecording { speechRecognizer.stop() }
                isChatVisible.toggle()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color(red: 44/255, green: 204/255, blue: 211/255))
                        .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
                    Image(systemName: isChatVisible ? "xmark" : "sparkles")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .animation(.spring(duration: 0.2), value: isChatVisible)
                }
                .frame(width: 48, height: 48)
                .overlay(alignment: .topTrailing) {
                    if unreadCount > 0 {
                        Text("\(unreadCount)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 5)
                            .frame(minWidth: 20, minHeight: 20)
                            .background(.red, in: Capsule())
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12 + bottomInset)
    }

    private var promptCapsule: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            TextField(
                speechRecognizer.isRecording ? "Listening..." : "Ask anything...",
                text: $promptText
            )
            .submitLabel(.send)
            .onSubmit(sendPrompt)
            if !promptText.trimmingCharacters(in: .whitespaces).isEmpty && !speechRecognizer.isRecording {
                Button(action: sendPrompt) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.tint)
                }
                .transition(.scale.combined(with: .opacity))
            }
            Button {
                speechRecognizer.toggle()
            } label: {
                Image(systemName: speechRecognizer.isRecording ? "waveform" : "mic")
                    .font(.title3)
                    .foregroundStyle(speechRecognizer.isRecording ? .red : .secondary)
                    .symbolEffect(.variableColor, isActive: speechRecognizer.isRecording)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .botClientGlass(in: Capsule())
        .animation(.spring(duration: 0.2), value: promptText.trimmingCharacters(in: .whitespaces).isEmpty)
        .onChange(of: speechRecognizer.transcript) { _, newValue in
            promptText = newValue
        }
        .onChange(of: speechRecognizer.isRecording) { _, isNowRecording in
            guard !isNowRecording, !promptText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
            sendPrompt()
        }
    }

    @ViewBuilder
    private var botThoughts: some View {
        if let thought = messenger.botThinking {
            HStack {
                Text(thought)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                Spacer()
            }
            .frame(height: 20)
        }
    }

    @ViewBuilder
    private var userActionChoices: some View {
        if !messenger.userActionChoices.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(messenger.userActionChoices) { choice in
                        Text(choice.title)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .botClientGlass(in: Capsule())
                            .contentShape(Capsule())
                            .onTapGesture { messenger.send(prompt: choice.botPrompt) }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func sendPrompt() {
        let prompt = promptText.trimmingCharacters(in: .whitespaces)
        guard !prompt.isEmpty else { return }
        if speechRecognizer.isRecording { speechRecognizer.stop() }
        messenger.send(prompt: prompt)
        promptText = ""
    }

}

struct BotClientChatView: View {

    let messenger: BotClientMessenger

    @State private var scrollViewHeight: CGFloat = 0
    @State private var centeredId: String?
    private var lastId: String? { messenger.conversation.last?.id }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(messenger.conversation) { turn in
                        row(for: turn)
                            .id(turn.id)
                            .opacity(centeredId == nil || centeredId == turn.id ? 1.0 : 0.2)
                            .animation(.easeInOut(duration: 0.12), value: centeredId)
                            .background {
                                GeometryReader { geo in
                                    Color.clear.preference(
                                        key: ItemMidYKey.self,
                                        value: [ItemMidY(
                                            id: turn.id,
                                            midY: geo.frame(in: .named("chatScrollView")).midY
                                        )]
                                    )
                                }
                            }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
            }
            .coordinateSpace(.named("chatScrollView"))
            .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { scrollViewHeight = $0 })
            .onPreferenceChange(ItemMidYKey.self) { items in
                guard scrollViewHeight > 0, !items.isEmpty else { return }
                let viewCenter = scrollViewHeight / 2
                // If the last message is visible but sits below the visual centre,
                // the view cannot scroll further to centre it — keep it focused.
                if let lastId,
                   let lastItem = items.first(where: { $0.id == lastId }),
                   lastItem.midY > viewCenter,
                   lastItem.midY <= scrollViewHeight {
                    centeredId = lastId
                    return
                }
                centeredId = items.min(by: { abs($0.midY - viewCenter) < abs($1.midY - viewCenter) })?.id
            }
            .defaultScrollAnchor(.top)
            .onChange(of: lastId) { _, id in
                guard let id else { return }
                withAnimation(.smooth) { proxy.scrollTo(id, anchor: .top) }
            }
            .task {
                guard let lastId else { return }
                proxy.scrollTo(lastId, anchor: .top)
            }
        }
    }

    @ViewBuilder
    private func row(for turn: BotClientMessenger.ConversationTurn) -> some View {
        switch turn.speaker {
        case .user:
            HStack {
                Spacer(minLength: 60)
                messageText(turn.content, isMarkdown: false)
                    .botClientGlass(in: RoundedRectangle(cornerRadius: 18), isUser: true)
            }
        case .bot:
            HStack {
                messageText(turn.content, isMarkdown: true)
                    .botClientGlass(in: RoundedRectangle(cornerRadius: 18), isUser: false)
                Spacer(minLength: 60)
            }
        }
    }

    @ViewBuilder
    private func messageText(_ content: String, isMarkdown: Bool) -> some View {
        Group {
            if isMarkdown,
               let attributed = try? AttributedString(
                   markdown: content,
                   options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
               ) {
                Text(attributed)
            } else {
                Text(content)
            }
        }
        .font(.body)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}

// MARK: - Centered row tracking

private struct ItemMidY: Equatable {
    let id: String
    let midY: CGFloat
}

private struct ItemMidYKey: PreferenceKey {
    static let defaultValue: [ItemMidY] = []
    static func reduce(value: inout [ItemMidY], nextValue: () -> [ItemMidY]) {
        value.append(contentsOf: nextValue())
    }
}

// MARK: - Glass effect helpers

extension View {
    @ViewBuilder
    func botClientGlass<S: InsettableShape>(in shape: S, isUser: Bool = false) -> some View {
        if #available(iOS 26, *) {
            self
                .foregroundStyle(.primary)
                .glassEffect(in: shape)
        } else {
            let color: Color = isUser
                ? Color(white: 0.15, opacity: 0.85)
                : Color(red: 44/255, green: 204/255, blue: 211/255, opacity: 0.85)
            self
                .foregroundStyle(.white)
                .background(color, in: shape)
        }
    }
}


struct BotClientWebView: View {

    let messenger: BotClientMessenger

    let apiKey: String

    init(apiKey: String, messenger: BotClientMessenger) {
        self.apiKey = apiKey
        self.messenger = messenger
    }

    var body: some View {
        BotClientWebViewRepresentable(
            apiKey: apiKey,
            messenger: messenger
        )
    }
}

// MARK: - UIViewControllerRepresentable

struct BotClientWebViewRepresentable: UIViewControllerRepresentable {

    let apiKey: String
    let messenger: BotClientMessenger

    func makeUIViewController(context: Context) -> BotClientWebViewController {
        let controller = BotClientWebViewController(
            apiKey: apiKey,
            didReceiveScriptMessage: context.coordinator.webViewController(didReceive:)
        )
        // The WKWebView is invisible (opacity 0) and used only as a JS bridge.
        // Disable UIKit interaction so it doesn't intercept touches on the overlay window.
        controller.view.isUserInteractionEnabled = false
        messenger.webMessageSender = controller.messageSender

        return controller
    }

    func updateUIViewController(_ uiViewController: BotClientWebViewController, context: Context) {
        messenger.webMessageSender = uiViewController.messageSender
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(messenger: messenger)
    }

    final class Coordinator: NSObject {

        let messenger: BotClientMessenger

        init(messenger: BotClientMessenger) {
            self.messenger = messenger
        }

        @MainActor
        func webViewController(didReceive scriptMessage: BotClientJSONAPI.ScriptMessage) {
            switch scriptMessage {
            case .ready:
                BotClientMessenger.log("[BotClientWebViewRepresentable] should handle ready")
                messenger.handleClientInteractionReady()
            case .messageBlock(let text):
                BotClientMessenger.log("[BotClientWebViewRepresentable] should handle message: \(text)")
                messenger.handleMessageReceived(text)
            case let .toolRequest(tool, id):
                BotClientMessenger.log("[BotClientWebViewRepresentable] should handle tool: \(tool)")
                Task { await messenger.handleToolRequest(tool: tool, requestId: id) }
            case .persistMemory(let data):
                messenger.persistMemory(data)
            case .error:
                BotClientMessenger.log("[BotClientWebViewRepresentable] should handle error")
            case .log(let entry):
                BotClientMessenger.log("[BotClientWebViewRepresentable] web log: \(entry)")
            }
        }
    }
}
