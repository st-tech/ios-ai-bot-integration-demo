import SwiftUI
import BotClient

struct SetGoalView: View {
    let preselectedMoveId: String?

    @Environment(\.dismiss) private var dismiss
    @Environment(TrainingManager.self) private var trainingManager
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(BotClientMessenger.self) private var messenger

    @State private var selectedMoveId: String
    @State private var goalKind: String
    @State private var targetValue = 10

    private let goalKinds = ["Land it cleanly", "Hit a 10-rep streak", "Hit a 20-rep streak"]

    init(preselectedMoveId: String?) {
        self.preselectedMoveId = preselectedMoveId
        _selectedMoveId = State(initialValue: preselectedMoveId ?? "")
        _goalKind = State(initialValue: "Hit a 10-rep streak")
    }

    var body: some View {
        Form {
            Section("Move") {
                Picker("Move", selection: $selectedMoveId) {
                    ForEach(trainingManager.moves) { move in
                        Text(LocalizedStringKey(move.name)).tag(move.id)
                    }
                }
            }
            Section("Goal") {
                Picker("Goal", selection: $goalKind) {
                    ForEach(goalKinds, id: \.self) { kind in
                        Text(LocalizedStringKey(kind)).tag(kind)
                    }
                }
                Stepper("Target: \(targetValue)", value: $targetValue, in: 1...50)
            }
            Section {
                Button("Save Goal") {
                    saveGoal()
                }
                .disabled(selectedMoveId.isEmpty)
            }
        }
        .navigationTitle("Set a Goal")
        .onAppear {
            if selectedMoveId.isEmpty {
                selectedMoveId = trainingManager.moves.first?.id ?? ""
            }
        }
    }

    private var canSetAnotherGoal: Bool {
        subscriptionManager.isFeatureUnlocked(.unlimitedGoals) || trainingManager.activeGoals.isEmpty
    }

    private func saveGoal() {
        guard canSetAnotherGoal else {
            navigationManager.presentPaywall(.goalLimitReached)
            return
        }
        trainingManager.addGoal(moveId: selectedMoveId, goalKind: goalKind, targetValue: targetValue)
        messenger.goalUpdated()
        dismiss()
    }
}
