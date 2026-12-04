import SwiftUI

@Observable
@MainActor
public class BotClientMessenger {

    public struct NavigationToolResult: Codable {
        let requestedSection: String
        let resultingSection: String
        let changeReason: String?

        public init(requestedSection: String) {
            self.init(requestedSection: requestedSection, resultingSection: requestedSection, changeReason: nil)
        }

        public init(requestedSection: String, resultingSection: String, changeReason: String?) {
            self.requestedSection = requestedSection
            self.resultingSection = resultingSection
            self.changeReason = changeReason
        }
    }

    public struct GoalContext: Codable {
        public let subject: String
        public let goalType: String
        public let goalValue: String

        public init(subject: String, goalType: String, goalValue: String) {
            self.subject = subject
            self.goalType = goalType
            self.goalValue = goalValue
        }
    }

    public struct MetricToolResult: Codable {
        let name: String
        let value: Double
        let unit: String

        public init(name: String, value: Double, unit: String) {
            self.name = name
            self.value = value
            self.unit = unit
        }
    }

    public struct StartContext {
        public let userName: String
        public let userAge: Int
        public let userGender: String
        public let appStartDate: Date?
        public let numberOfSessions: Int
        public let lastSessionDate: Date?
        public let planType: String
        public let accessibleFeatures: [String]
        public let upgradeableFeatures: [String]
        public let numberOfGoals: Int
        public let numberOfAchievedGoals: Int
        public let activeGoals: [GoalContext]
        /// BCP-47 language code (e.g. "en", "ja") the bot should reply in by default,
        /// unless the user writes in a different language.
        public let preferredLanguage: String

        public init(
            userName: String,
            userAge: Int,
            userGender: String,
            appStartDate: Date?,
            numberOfSessions: Int,
            lastSessionDate: Date?,
            planType: String,
            accessibleFeatures: [String],
            upgradeableFeatures: [String],
            numberOfGoals: Int,
            numberOfAchievedGoals: Int,
            activeGoals: [GoalContext],
            preferredLanguage: String = "en"
        ) {
            self.userName = userName
            self.planType = planType
            self.userAge = userAge
            self.userGender = userGender
            self.appStartDate = appStartDate
            self.numberOfSessions = numberOfSessions
            self.lastSessionDate = lastSessionDate
            self.accessibleFeatures = accessibleFeatures
            self.upgradeableFeatures = upgradeableFeatures
            self.numberOfGoals = numberOfGoals
            self.numberOfAchievedGoals = numberOfAchievedGoals
            self.activeGoals = activeGoals
            self.preferredLanguage = preferredLanguage
        }
    }

    enum Speaker {
        case user, bot
    }

    struct ConversationTurn: Identifiable {
        let id: String = UUID().uuidString
        let content: String
        let speaker: Speaker
    }

    struct UserActionChoice: Identifiable {
        let id: String = UUID().uuidString
        let title: String
        let botPrompt: String
    }

    private(set) var messages: [String] = []
    private(set) var prompts: [String] = []
    private(set) var conversation: [ConversationTurn] = []
    private(set) var botThinking: String? = "starting..."

    private(set) var userActionChoices: [UserActionChoice] = []

    private let metricTool: (String) async -> Result<MetricToolResult, Error>
    public var navigationTool: (String) async -> Result<NavigationToolResult, Error>
    public var contextTool: (() -> StartContext?)?

    var webMessageSender: WebMessageSender?

    private var isWebInteractionReady = false
    private var hasStarted = false

    public init(
        metricTool: @escaping (String) async -> Result<MetricToolResult, Error>,
        navigationTool: @escaping (String) async -> Result<NavigationToolResult, Error>
    ) {
        self.metricTool = metricTool
        self.navigationTool = navigationTool
    }

    public func start() {
        startIfReady()
    }

    public func sessionCompleted() {
        guard let context = contextTool?() else { return }
        botThinking = "thinking..."
        webMessageSender?.send(SessionCompletedMessage(
            numberOfSessions: "\(context.numberOfSessions)",
            lastSessionDate: context.lastSessionDate?.formatted() ?? "never"
        ))
    }

    public func goalUpdated() {
        guard let context = contextTool?() else { return }
        botThinking = "thinking..."
        webMessageSender?.send(GoalUpdatedMessage(context: context))
    }

    public func goalAchieved() {
        guard let context = contextTool?() else { return }
        botThinking = "thinking..."
        webMessageSender?.send(GoalAchievedMessage(context: context))
    }

    func log(_ entry: String) {
        Self.log(entry)
    }

    nonisolated
    static func log(_ entry: String) {
        print("[BotClient.Log] \(entry)")
        logQueue.async { appendToLogFile("[BotClient.Log] \(entry)\n") }
    }

    nonisolated
    static func clearLog() {
        logQueue.async {
            guard let url = logFileURL else { return }
            try? FileManager.default.removeItem(at: url)
        }
    }

    private nonisolated static let logQueue = DispatchQueue(label: "com.botclient.logging")
    private nonisolated static let memoryQueue = DispatchQueue(label: "com.botclient.memory")

    private nonisolated static var botClientDirectory: URL? {
        guard let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        let dir = appSupport.appendingPathComponent("BotClient", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private nonisolated static var logFileURL: URL? {
        botClientDirectory?.appendingPathComponent("bot_client.log")
    }

    private nonisolated static var memoryFileURL: URL? {
        botClientDirectory?.appendingPathComponent("memory.json")
    }

    private nonisolated static func appendToLogFile(_ text: String) {
        guard let url = logFileURL, let data = text.data(using: .utf8) else { return }
        if FileManager.default.fileExists(atPath: url.path) {
            guard let handle = try? FileHandle(forWritingTo: url) else { return }
            handle.seekToEndOfFile()
            handle.write(data)
            handle.closeFile()
        } else {
            try? data.write(to: url)
        }
    }
}

// MARK: API

extension BotClientMessenger {

    func handleClientInteractionReady() {
        isWebInteractionReady = true
        startIfReady()
    }

    func startIfReady() {
        guard !hasStarted, isWebInteractionReady, let context = contextTool?() else { return }
        BotClientMessenger.clearLog()
        let memory = loadMemory()
        if !memory.isEmpty {
            webMessageSender?.send(LoadMemoryMessage(data: memory))
        }
        webMessageSender?.send(StartMessage(context: context))
        hasStarted = true
    }

    func persistMemory(_ data: [String: String]) {
        let dataCopy = data
        Self.memoryQueue.async {
            guard let url = Self.memoryFileURL,
                  let json = try? JSONEncoder().encode(dataCopy) else { return }
            try? json.write(to: url, options: .atomic)
        }
    }

    private func loadMemory() -> [String: String] {
        guard let url = Self.memoryFileURL,
              let data = try? Data(contentsOf: url),
              let dict = try? JSONDecoder().decode([String: String].self, from: data)
        else { return [:] }
        return dict
    }

    @MainActor
    func send(prompt: String) {
        prompts.append(prompt)
        conversation.append(ConversationTurn(content: prompt, speaker: .user))

        log("[BotClientMessenger] sending prompt: \(prompt)")
        webMessageSender?.send(UserPrompt(prompt: prompt))

        botThinking = "thinking..."
    }

    @MainActor
    func handleToolRequest(tool: BotClientJSONAPI.Tool, requestId: String) async {
        switch tool {
        case let .metric(name):
            log("[BotClientMessenger] metric request for \(name)")
            botThinking = "looking for metrics..."
            switch await metricTool(name) {
            case .success(let result):
                log("[BotClientMessenger] metric request success for \(name)")
                botThinking = "metric found..."
                guard let response = MetricToolResponse(requestId: requestId, result: result) else {
                    webMessageSender?.send(MetricToolErrorResponse(requestId: requestId, error: "Failed to encode metric result"))
                    return
                }
                webMessageSender?.send(response)
            case .failure(let error):
                log("[BotClientMessenger] metric request failure for \(name): \(error)")
                botThinking = "metric not found..."
                webMessageSender?.send(MetricToolErrorResponse(requestId: requestId, error: error.localizedDescription))
            }
        case let .navigation(section):
            log("[BotClientMessenger] navigation request for \(section)")
            switch await navigationTool(section) {
            case .success(let result):
                log("[BotClientMessenger] navigation success for \(section) → \(result.resultingSection)")
                webMessageSender?.send(NavigationToolResponse(requestId: requestId, navigationResult: result))
            case .failure(let error):
                log("[BotClientMessenger] navigation failure for \(section): \(error)")
                webMessageSender?.send(NavigationToolErrorResponse(requestId: requestId, error: error.localizedDescription))
            }
        case let .userActionChoices(choices):
            log("[BotClientMessenger] user actions request \(choices)")
            userActionChoices = choices.map {
                UserActionChoice(title: $0.displayText, botPrompt: $0.botPrompt)
            }
            webMessageSender?.send(ToolVoidResponse(requestId: requestId))
        }
    }

    func handleMessageReceived(_ message: String) {
        log("[BotClientMessenger] message received \(message)")
        messages.append(message)
        conversation.append(ConversationTurn(content: message, speaker: .bot))
        botThinking = nil
    }
}

// MARK: - Preview helpers

#if DEBUG
extension BotClientMessenger {
    public func seedForPreview() {
        conversation = [
            ConversationTurn(
                content: "Welcome! 🎉 Since you're brand new here, the best first step is to log your first session. I've added a few options below to get you started.",
                speaker: .bot
            ),
            ConversationTurn(content: "How do I log a session?", speaker: .user),
            ConversationTurn(
                content: "Open the home screen and tap the log-session button whenever you finish training — it takes just a few seconds and keeps your stats up to date.",
                speaker: .bot
            ),
        ]
        userActionChoices = [
            UserActionChoice(title: "Log my first session", botPrompt: "I'd like to log my first session."),
            UserActionChoice(title: "Set a goal", botPrompt: "How do I set a goal?"),
            UserActionChoice(title: "What can you help with?", botPrompt: "What can you help me with?"),
        ]
    }
}
#endif
