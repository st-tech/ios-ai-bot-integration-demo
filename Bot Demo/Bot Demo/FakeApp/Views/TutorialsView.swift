import SwiftUI

struct TutorialsView: View {
    @Environment(TrainingManager.self) private var trainingManager
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(NavigationManager.self) private var navigationManager

    var body: some View {
        @Bindable var navigationManager = navigationManager
        NavigationStack(path: $navigationManager.tutorialsPath) {
            List(trainingManager.tutorials) { tutorial in
                let isLocked = tutorial.isPremium && !subscriptionManager.isFeatureUnlocked(.advancedTutorials)
                Button {
                    if isLocked {
                        navigationManager.presentPaywall(.lockedTutorial)
                    } else {
                        navigationManager.tutorialsPath.append(TutorialsRoute.detail(tutorial.id))
                    }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(LocalizedStringKey(tutorial.title))
                                .foregroundStyle(.primary)
                            Text(LocalizedStringKey(tutorial.summary))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if isLocked {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Tutorials")
            .navigationDestination(for: TutorialsRoute.self) { route in
                switch route {
                case .detail(let tutorialId):
                    if let tutorial = trainingManager.tutorials.first(where: { $0.id == tutorialId }) {
                        TutorialDetailView(tutorial: tutorial)
                    }
                }
            }
        }
    }
}
