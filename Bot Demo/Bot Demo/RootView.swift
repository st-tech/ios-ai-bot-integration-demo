import SwiftUI
import BotClient

struct RootView: View {
    @State private var userManager = UserManager()
    @State private var subscriptionManager = SubscriptionManager()
    @State private var trainingManager = TrainingManager()
    @State private var navigationManager = NavigationManager()
    @State private var messenger: BotClientMessenger?
    @State private var windowManager = BotWindowManager()

    var body: some View {
        Group {
            if userManager.currentUser != nil, let messenger {
                ParkourTabView()
                    .environment(messenger)
            } else {
                ProfilePickerView()
            }
        }
        .environment(userManager)
        .environment(subscriptionManager)
        .environment(trainingManager)
        .environment(navigationManager)
        .onChange(of: userManager.currentUser) { _, _ in
            handleUserChange()
        }
    }

    private func handleUserChange() {
        guard userManager.currentUser != nil else {
            windowManager.teardown()
            messenger = nil
            return
        }

        let newMessenger = BotClientMessenger(
            metricTool: BotIntegration.makeMetricTool(trainingManager: trainingManager),
            navigationTool: BotIntegration.makeNavigationTool(
                navigationManager: navigationManager,
                subscriptionManager: subscriptionManager,
                trainingManager: trainingManager
            )
        )
        newMessenger.contextTool = BotIntegration.makeContextTool(
            userManager: userManager,
            subscriptionManager: subscriptionManager,
            trainingManager: trainingManager
        )

        messenger = newMessenger
        windowManager.install(messenger: newMessenger, apiKey: BotConfig.apiKey, bottomInset: 60)
        windowManager.show()
        newMessenger.start()
    }
}

#Preview {
    RootView()
}
