import Foundation
import WebKit

protocol ScriptMessageSendable: Encodable {
    static var apiName: String { get }
}

protocol ParameterizedScriptMessageSendable: ScriptMessageSendable {}

@MainActor
class WebMessageSender {

    let webView: WKWebView

    init(webView: WKWebView) {
        self.webView = webView
    }

    /// Converts to JSON object with names parameters e.g. apiName({ "name": "value" })
    func send<Function: ScriptMessageSendable>(_ function: Function) {
        do {
            let data = try JSONEncoder().encode(function)
            guard let jsonString = String(data: data, encoding: .utf8) else {
                print("Unable to create javascript message")
                return
            }

            evaluateJavaScript(
                "\(Function.apiName)(\(jsonString));"
            )
        } catch {
            print("Unable to encode parameters", error)
        }
    }

    /// Converts values to comma separated parameters e.g. apiName("value1", "value2")
    func send<Function: ParameterizedScriptMessageSendable>(_ function: Function) {
        let mirror = Mirror(reflecting: function)
        let values = mirror.children.map { child in
            child.value is String ? "'\(child.value)'" : "\(child.value)"
        }
        let jsonString = values.joined(separator: ",")

        evaluateJavaScript(
            "\(Function.apiName)(\(jsonString));"
        )
    }

    private func evaluateJavaScript(_ script: String) {
#if DEBUG
        if NSClassFromString("XCTest") == nil {
            print(script) // Use print instead of Logger is because of long text being trailing truncated by Logger
        }
#endif
        webView.evaluateJavaScript(script) { data, error in
            if let error = error {
                print("Error executing script: \(error)")
            }
        }
    }

}
