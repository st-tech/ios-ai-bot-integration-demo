import Foundation

public struct BotClientJSONAPI: Sendable {

    private static let scheme = "BotClientJSONAPI"

    private init () {}
}

// MARK: - Tools

extension BotClientJSONAPI.ToolInput {
    init?(input: String) {
        let decoder = JSONDecoder()
        guard let toolInput = try? decoder.decode(Self.self, from: Data(input.utf8)) else {
            return nil
        }
        self = toolInput
    }
}

extension BotClientJSONAPI {

    protocol ToolInput: Decodable {
        static var apiName: String { get }
        init?(input: String)
    }

    enum Tool: Equatable, Hashable {
        case metric(name: String)
        case navigation(section: String)
        case userActionChoices([UserActionChoice])

        init?(name: String, input: String) {
            let toolInput: ToolInput? = switch name {
            case MetricToolInput.apiName:
                MetricToolInput(input: input)
            case NavigationToolInput.apiName:
                NavigationToolInput(input: input)
            case UserActionToolInput.apiName:
                UserActionToolInput(input: input)
            default:
                nil
            }
            self.init(toolInput)
        }

        private init?(_ input: ToolInput?) {
            switch input {
            case let toolInput as MetricToolInput:
                self = .metric(name: toolInput.name)
            case let toolInput as NavigationToolInput:
                self = .navigation(section: toolInput.section)
            case let toolInput as UserActionToolInput:
                self = .userActionChoices(toolInput.choices)
            default:
                return nil
            }
        }
    }

    struct MetricToolInput: ToolInput {
        static let apiName = "metric"
        let name: String
    }

    struct NavigationToolInput: ToolInput {
        static let apiName = "navigation"
        let section: String
    }

    struct UserActionToolInput: ToolInput {
        static let apiName = "userAction"
        let choices: [UserActionChoice]
    }

    struct UserActionChoice: Decodable, Equatable, Hashable {
        let displayText: String
        let botPrompt: String
    }

    static func createToolRequest(from components: URLComponents) -> ScriptMessage {
        guard let toolName = components.queryString("tool"),
              let input = components.queryString("input"),
              let requestId = components.queryString("requestId"),
              let tool = Tool(name: toolName, input: input)
        else {
            return .error
        }
        return .toolRequest(tool: tool, requestId: requestId)
    }

}

// MARK: - Javascript callback messages

extension BotClientJSONAPI {

    enum ScriptMessage: Hashable, ScriptMessageReceivable {
        static let logName: String = "BotClientLogHandler"

        case ready
        case messageBlock(String)
        case toolRequest(tool: Tool, requestId: String)
        case persistMemory([String: String])
        case log(String)
        case error

        init?(from components: URLComponents) throws {
            guard components.scheme == BotClientJSONAPI.scheme, let host = components.host else { return nil }

            switch host {
            case "ready":
                self = .ready
            case "messageBlock":
                guard let text = components.queryString("text") else {
                    self = .error
                    return
                }
                self = .messageBlock(text)
            case "toolRequest":
                self = createToolRequest(from: components)
            case "persistMemory":
                guard let dataStr = components.queryString("data"),
                      let jsonData = dataStr.data(using: .utf8),
                      let dict = try? JSONDecoder().decode([String: String].self, from: jsonData)
                else {
                    self = .error
                    return
                }
                self = .persistMemory(dict)
            case "log":
                guard let text = components.queryString("entry") else {
                    return nil
                }
                self = .log(text)
            default:
                return nil
            }
        }
    }

    enum Error: Swift.Error {
        case invalidId
    }
}

extension URLComponents {

    func queryString(_ name: String) -> String? {
        queryItems?.first(where: { $0.name == name })?.value
    }

    func queryInt(_ name: String) -> Int? {
        guard let string = queryString(name) else {
            return nil
        }

        return Int(string)
    }
}
