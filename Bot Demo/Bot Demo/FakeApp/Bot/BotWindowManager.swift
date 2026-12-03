import SwiftUI
import UIKit
import BotClient

/// A window that only intercepts touches landing within the bot's own floating
/// button/chat-panel region — everything else passes straight through to the
/// window beneath it.
///
/// SwiftUI typically renders simple content (buttons, shapes) inside a single
/// backing view, so comparing hit-tested view identity against the hosting
/// controller's root view can't distinguish "touched the button" from "touched
/// empty space" above it — both resolve to the same view. Instead we mirror the
/// bot UI's own layout constants (from `BotClientWebView.swift`'s `inputRow` /
/// `chatContent`) to compute its actual on-screen frame and test the touch point
/// against that geometry directly, before ever consulting the view hierarchy.
final class PassthroughWindow: UIWindow {
    /// Updated via BotClient's onChatVisibilityChange callback.
    var isChatVisible = false
    var bottomInset: CGFloat = 0

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard botInteractiveFrame.contains(point) else { return nil }
        let hit = super.hitTest(point, with: event)
        return hit == self ? nil : hit
    }

    /// The region the bot UI currently occupies, in window coordinates. When chat
    /// is closed this is just the toggle button; when open it expands to cover
    /// the full-width chat panel above it.
    private var botInteractiveFrame: CGRect {
        let buttonSize: CGFloat = 48
        let paddingH: CGFloat = 16
        let paddingB: CGFloat = 12 + bottomInset + safeAreaInsets.bottom

        let buttonRight = bounds.width - paddingH
        let buttonLeft = buttonRight - buttonSize
        let buttonBottom = bounds.height - paddingB
        let buttonTop = buttonBottom - buttonSize

        if isChatVisible {
            let panelHeight: CGFloat = 280 + 30
            return CGRect(
                x: 0,
                y: buttonTop - panelHeight,
                width: bounds.width,
                height: panelHeight + buttonSize + paddingB
            )
        } else {
            return CGRect(
                x: buttonLeft - 12,
                y: buttonTop - 12,
                width: buttonSize + paddingH + 12,
                height: buttonSize + 24
            )
        }
    }
}

@MainActor
final class BotWindowManager {
    private var window: PassthroughWindow?
    private weak var mainWindow: UIWindow?
    private var keyboardObserver: NSObjectProtocol?

    func install(messenger: BotClientMessenger, apiKey: String, bottomInset: CGFloat = 0) {
        guard window == nil else { return }
        guard let scene = (UIApplication.shared.connectedScenes
            .first(where: { $0.activationState == .foregroundActive })
            ?? UIApplication.shared.connectedScenes.first) as? UIWindowScene
        else { return }

        let originalKeyWindow = scene.windows.first(where: { $0.isKeyWindow })
        mainWindow = originalKeyWindow

        let window = PassthroughWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.backgroundColor = .clear
        window.bottomInset = bottomInset

        let rootView = BotClient(
            apiKey: apiKey,
            messenger: messenger,
            bottomInset: bottomInset,
            onChatVisibilityChange: { [weak window] isVisible in
                window?.isChatVisible = isVisible
            }
        )
        let hosting = UIHostingController(rootView: rootView)
        hosting.view.backgroundColor = .clear
        window.rootViewController = hosting
        window.isHidden = false

        // Keep the main app window key so the rest of the app keeps receiving
        // normal touch/keyboard behavior — the overlay only needs to be key
        // transiently while its own text field is first responder.
        originalKeyWindow?.makeKey()

        keyboardObserver = NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillHideNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.mainWindow?.makeKey()
        }

        self.window = window
    }

    func show() {
        window?.isHidden = false
    }

    func hide() {
        window?.isHidden = true
    }

    func teardown() {
        if let keyboardObserver {
            NotificationCenter.default.removeObserver(keyboardObserver)
        }
        keyboardObserver = nil
        window?.isHidden = true
        window = nil
        mainWindow = nil
    }
}
