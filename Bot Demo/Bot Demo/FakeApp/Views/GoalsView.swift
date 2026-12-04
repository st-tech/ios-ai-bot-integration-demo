import SwiftUI
import BotClient

struct GoalsView: View {
    @Environment(TrainingManager.self) private var trainingManager
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(BotClientMessenger.self) private var messenger

    var body: some View {
        @Bindable var navigationManager = navigationManager
        NavigationStack(path: $navigationManager.goalsPath) {
            List {
                Section("Active Goals") {
                    if trainingManager.activeGoals.isEmpty {
                        Text("No active goals yet.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(trainingManager.activeGoals) { goal in
                        goalRow(goal)
                    }
                }
                Section("Achieved Goals") {
                    if trainingManager.achievedGoals.isEmpty {
                        Text("No goals achieved yet.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(trainingManager.achievedGoals) { goal in
                        goalRow(goal)
                    }
                }
            }
            .navigationTitle("Goals")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        navigationManager.showSetGoal()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationDestination(for: GoalsRoute.self) { route in
                switch route {
                case .setGoal(let moveId):
                    SetGoalView(preselectedMoveId: moveId)
                }
            }
        }
    }

    private func goalRow(_ goal: MoveGoal) -> some View {
        let move = trainingManager.move(id: goal.moveId)
        return VStack(alignment: .leading, spacing: 6) {
            Text(LocalizedStringKey(move?.name ?? goal.moveId))
                .font(.headline)
            Text(LocalizedStringKey(goal.goalKind))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if goal.isAchieved {
                Label("Achieved", systemImage: "checkmark.seal.fill")
                    .font(.caption)
                    .foregroundStyle(.green)
            } else {
                ProgressView(value: Double(goal.currentValue), total: Double(goal.targetValue))
                Text("\(goal.currentValue)/\(goal.targetValue)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Mark achieved (demo)") {
                    trainingManager.markAchieved(goal.id)
                    messenger.goalAchieved()
                }
                .font(.caption)
            }
        }
        .padding(.vertical, 4)
    }
}
