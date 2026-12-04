import SwiftUI
import BotClient

struct HomeView: View {
    @Environment(UserManager.self) private var userManager
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(TrainingManager.self) private var trainingManager
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(BotClientMessenger.self) private var messenger

    @State private var justLoggedMove: ParkourMove?

    var body: some View {
        @Bindable var navigationManager = navigationManager
        NavigationStack(path: $navigationManager.homePath) {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Hey, \(userManager.currentUser?.name ?? "there")!")
                            .font(.title2.bold())
                        Text("\(subscriptionManager.currentPlanOption.displayName) plan")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("Your Stats") {
                    LabeledContent("Training sessions", value: "\(trainingManager.numberOfSessions)")
                    LabeledContent("Active goals", value: "\(trainingManager.activeGoals.count)")
                    LabeledContent("Achieved goals", value: "\(trainingManager.achievedGoals.count)")
                }

                Section {
                    Button {
                        logSession()
                    } label: {
                        Label("Log a training session", systemImage: "plus.circle.fill")
                    }
                    if let justLoggedMove {
                        let moveName = String(localized: String.LocalizationValue(justLoggedMove.name))
                        Text("Logged a session for \(moveName) 🎉")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("ParkourPro")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        navigationManager.showProfile()
                    } label: {
                        Image(systemName: "person.crop.circle")
                    }
                }
            }
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .profile:
                    ProfileView()
                }
            }
        }
    }

    private func logSession() {
        guard let move = trainingManager.moves.randomElement() else { return }
        trainingManager.logSession(moveId: move.id)
        justLoggedMove = move
        messenger.sessionCompleted()
    }
}
