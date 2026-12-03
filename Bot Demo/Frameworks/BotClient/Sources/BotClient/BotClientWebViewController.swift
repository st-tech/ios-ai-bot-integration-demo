import UIKit
import WebKit

final class BotClientWebViewController: BaseWebBridgeViewController<BotClientJSONAPI.ScriptMessage> {

    private let apiKey: String

    init(
        apiKey: String,
        didReceiveScriptMessage: @escaping (BotClientJSONAPI.ScriptMessage) -> Void
    ) {
        self.apiKey = apiKey
        let url = Bundle.module.url(forResource: "index", withExtension: "html", subdirectory: "BotClientWebResources")!

        super.init(
            indexURL: url,
            didReceiveScriptMessage: didReceiveScriptMessage
        )
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        let keyScript = WKUserScript(
            source: "window.__ANTHROPIC_API_KEY__ = '\(apiKey)';",
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        webView.configuration.userContentController.addUserScript(keyScript)

        super.viewDidLoad()
    }

    override func render() {

    }
}
