import Foundation

protocol ToolResponse: ScriptMessageSendable {
    var requestId: String { get }
    var result: String { get }
}

extension ToolResponse {
    static var apiName: String { "toolResponse" }
}

protocol ToolErrorResponse: ScriptMessageSendable {
    var requestId: String { get }
    var error: String { get }
}

extension ToolErrorResponse {
    static var apiName: String { "toolErrorResponse" }
}

extension BotClientMessenger {

    struct UserPrompt: ScriptMessageSendable {
        static let apiName = "sendPrompt"

        let prompt: String
    }

    struct MetricToolResponse: ToolResponse {
        let requestId: String
        let result: String

        init?(requestId: String, result: MetricToolResult) {
            self.requestId = requestId

            do {
                let data = try JSONEncoder().encode(result)
                guard let jsonString = String(data: data, encoding: .utf8) else {
                    BotClientMessenger.log("Unable to create javascript message")
                    return nil
                }
                self.result = jsonString
            } catch {
                BotClientMessenger.log("Unable to encode parameters \(error)")
                return nil
            }
        }
    }

    struct MetricToolErrorResponse: ToolErrorResponse {
        let requestId: String
        let error: String
    }

    struct NavigationToolResponse: ToolResponse {
        let requestId: String
        let result: String

        init(requestId: String, navigationResult: NavigationToolResult) {
            self.requestId = requestId
            let data = (try? JSONEncoder().encode(navigationResult)) ?? Data()
            self.result = String(data: data, encoding: .utf8) ?? "{}"
        }
    }

    struct NavigationToolErrorResponse: ToolErrorResponse {
        let requestId: String
        let error: String
    }

    struct ToolVoidResponse: ToolResponse {
        let requestId: String
        let result: String = "{}"
    }

    struct SessionCompletedMessage: ScriptMessageSendable {
        static let apiName = "sessionCompleted"
        let numberOfSessions: String
        let lastSessionDate: String
    }

    struct LoadMemoryMessage: ScriptMessageSendable {
        static let apiName = "loadMemory"
        let data: [String: String]
    }

    struct GoalUpdatedMessage: ScriptMessageSendable {
        static let apiName = "goalUpdated"
        let numberOfGoals: String
        let numberOfAchievedGoals: String
        let activeGoals: [BotClientMessenger.GoalContext]

        init(context: BotClientMessenger.StartContext) {
            self.numberOfGoals = "\(context.numberOfGoals)"
            self.numberOfAchievedGoals = "\(context.numberOfAchievedGoals)"
            self.activeGoals = context.activeGoals
        }
    }

    struct GoalAchievedMessage: ScriptMessageSendable {
        static let apiName = "goalAchieved"
        let numberOfGoals: String
        let numberOfAchievedGoals: String
        let activeGoals: [BotClientMessenger.GoalContext]

        init(context: BotClientMessenger.StartContext) {
            self.numberOfGoals = "\(context.numberOfGoals)"
            self.numberOfAchievedGoals = "\(context.numberOfAchievedGoals)"
            self.activeGoals = context.activeGoals
        }
    }

    struct StartMessage: ScriptMessageSendable {
        static let apiName = "start"
        let userName: String
        let userAge: String
        let userGender: String
        let appStartDate: String
        let numberOfSessions: String
        let lastSessionDate: String
        let planType: String
        let accessibleFeatures: [String]
        let upgradeableFeatures: [String]
        let numberOfGoals: String
        let numberOfAchievedGoals: String
        let activeGoals: [BotClientMessenger.GoalContext]
        let preferredLanguage: String

        init(context: BotClientMessenger.StartContext) {
            self.userName = context.userName
            self.userGender = context.userGender
            self.userAge = "\(context.userAge)"
            self.appStartDate = context.appStartDate?.formatted() ?? "unknown"
            self.numberOfSessions = "\(context.numberOfSessions)"
            self.lastSessionDate = context.lastSessionDate?.formatted() ?? "never"
            self.planType = context.planType
            self.accessibleFeatures = context.accessibleFeatures
            self.upgradeableFeatures = context.upgradeableFeatures
            self.numberOfGoals = "\(context.numberOfGoals)"
            self.numberOfAchievedGoals = "\(context.numberOfAchievedGoals)"
            self.activeGoals = context.activeGoals
            self.preferredLanguage = context.preferredLanguage
        }
    }
}
