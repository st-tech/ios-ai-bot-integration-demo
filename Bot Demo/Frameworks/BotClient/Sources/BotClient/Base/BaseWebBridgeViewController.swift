import UIKit
import WebKit

class BaseWebBridgeViewController<ScriptMessage: ScriptMessageReceivable>: UIViewController, WKNavigationDelegate {

    lazy var webView: WKWebView = Self.makeWebView(navigationDelegate: self)
    lazy var scriptMessageHandler = ScriptMessageHandler<ScriptMessage>(logName: ScriptMessage.logName)
    lazy var messageSender = WebMessageSender(webView: webView)
    private var logHandlerAdded = false
    private var scriptMessages: AsyncStream<ScriptMessage>?
    private var monitoringScriptMessagesTask: Task<Void, Never>?

    private let indexURL: URL
    private let didReceiveScriptMessage: (ScriptMessage) -> Void

    init(
        indexURL: URL,
        didReceiveScriptMessage: @escaping (ScriptMessage) -> Void
    ) {
        self.indexURL = indexURL
        self.didReceiveScriptMessage = didReceiveScriptMessage

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addLogHandlerIfNecessary()
        webView.loadFileURL(indexURL, allowingReadAccessTo: indexURL)
        addMessageHandlerNecessary()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        addLogHandlerIfNecessary()
        addMessageHandlerNecessary()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        removeLogHandlerIfNecessary()

        endMonitoringScriptMessages()
    }

    private static func makeWebView(navigationDelegate: WKNavigationDelegate) -> WKWebView {
        let webView = WKWebView()
        webView.scrollView.contentInsetAdjustmentBehavior = .never // ignore safe area
        webView.isOpaque = false
        webView.frame = webView.bounds
        webView.navigationDelegate = navigationDelegate

        // To see the JS logs in debugger
        var source = "function captureLog(msg) { window.webkit.messageHandlers.\(ScriptMessage.logName).postMessage(msg); } window.console.log = captureLog;"
#if DEBUG
        source += "window.console.error = captureLog;"
        source += "window.console.warn = captureLog;"
#endif
        let script = WKUserScript(source: source, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        webView.configuration.userContentController.addUserScript(script)

        // To access files from the same container
        webView.configuration.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        return webView
    }

    private func addMessageHandlerNecessary() {
        guard scriptMessages == nil else { return }

        // Important: this stream must be created outside of Task and held as reference, otherwise memory leak occurs.
        scriptMessages = scriptMessageHandler.stream()
        startMonitoringScriptMessages()
    }

    private func addLogHandlerIfNecessary() {
        if !logHandlerAdded {
            webView.configuration.userContentController.add(scriptMessageHandler, name: ScriptMessage.logName)
            logHandlerAdded = true
        }
    }

    private func removeLogHandlerIfNecessary() {
        if logHandlerAdded {
            webView.configuration.userContentController.removeScriptMessageHandler(forName: ScriptMessage.logName)
            logHandlerAdded = false
        }
    }

    open func render() {
        fatalError("You must override render()")
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        render()
    }
}

extension BaseWebBridgeViewController {

    func startMonitoringScriptMessages() {
        monitoringScriptMessagesTask = Task { [weak self] in
            guard let self, let scriptMessages = self.scriptMessages else {
                return
            }

            for await scriptMessage in scriptMessages {
                print("[BaseWebBridgeViewController] script message: \(scriptMessage)")
                self.didReceiveScriptMessage(scriptMessage)
            }
        }
    }

    func endMonitoringScriptMessages() {
        monitoringScriptMessagesTask?.cancel()
        monitoringScriptMessagesTask = nil
        scriptMessages = nil
    }
}
