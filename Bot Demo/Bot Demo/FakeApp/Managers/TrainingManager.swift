import Foundation

@Observable
final class TrainingManager {
    let moves: [ParkourMove] = DemoData.moves
    let tutorials: [Tutorial] = DemoData.tutorials

    private(set) var sessions: [TrainingSession] = []
    private(set) var goals: [MoveGoal] = []

    func loadData(for user: ParkourUser) {
        if user.id == DemoData.jordan.id {
            sessions = DemoData.jordanSessions
            goals = DemoData.jordanGoals
        } else {
            sessions = DemoData.alexSessions
            goals = DemoData.alexGoals
        }
    }

    var numberOfSessions: Int { sessions.count }
    var lastSessionDate: Date? { sessions.map(\.date).max() }

    var activeGoals: [MoveGoal] { goals.filter { !$0.isAchieved } }
    var achievedGoals: [MoveGoal] { goals.filter(\.isAchieved) }

    func move(id: String) -> ParkourMove? {
        moves.first { $0.id == id }
    }

    func tutorial(forMoveId moveId: String) -> Tutorial? {
        tutorials.first { $0.moveId == moveId }
    }

    func bestStat(forMoveId moveId: String) -> (streak: Int, unit: String)? {
        let relevant = sessions.filter { $0.moveId == moveId }
        guard let best = relevant.map(\.successes).max() else { return nil }
        return (best, "clean reps")
    }

    @discardableResult
    func logSession(moveId: String) -> TrainingSession {
        let attempts = Int.random(in: 6...12)
        let successes = Int.random(in: 1...attempts)
        let session = TrainingSession(
            id: UUID().uuidString,
            date: Date(),
            moveId: moveId,
            attempts: attempts,
            successes: successes,
            notes: "Logged from Home"
        )
        sessions.append(session)
        return session
    }

    @discardableResult
    func addGoal(moveId: String, goalKind: String, targetValue: Int) -> MoveGoal {
        let goal = MoveGoal(
            id: UUID().uuidString,
            moveId: moveId,
            goalKind: goalKind,
            targetValue: targetValue,
            currentValue: 0,
            setAt: Date(),
            achievedAt: nil
        )
        goals.append(goal)
        return goal
    }

    func markAchieved(_ goalId: String) {
        guard let index = goals.firstIndex(where: { $0.id == goalId }) else { return }
        goals[index].currentValue = goals[index].targetValue
        goals[index].achievedAt = Date()
    }
}
