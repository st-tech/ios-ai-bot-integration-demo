import UIKit
import WebKit

protocol ScriptMessageReceivable: Sendable {
    static var logName: String { get }
    init?(from components: URLComponents) throws
}

class ScriptMessageHandler<ScriptMessage: ScriptMessageReceivable>: NSObject, WKScriptMessageHandler {

    let logName: String

    init(logName: String) {
        self.logName = logName
    }

    private var callbacks: [(ScriptMessage) -> Void] = []

    func stream() -> AsyncStream<ScriptMessage> {
        AsyncStream<ScriptMessage> { continuation in
            callbacks.append { message in
                continuation.yield(message)
            }
        }
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard
            message.name == logName,
            let messageBody = message.body as? String,
            let components = URLComponents(string: messageBody)
        else {
            print("[ScriptMessageHandler] did receive script message: \(message.body)")
            return
        }

        print("[ScriptMessageHandler] did receive script message: \(messageBody)")

        do {
            if let scriptMessage = try ScriptMessage(from: components) {
                callbacks.forEach { $0(scriptMessage) }
            }
        } catch {
            print("[ScriptMessageHandler] did receive script error", error)
        }
    }

}

