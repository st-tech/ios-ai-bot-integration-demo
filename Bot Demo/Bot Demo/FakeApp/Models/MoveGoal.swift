import Foundation

struct MoveGoal: Identifiable, Equatable {
    let id: String
    let moveId: String
    let goalKind: String
    let targetValue: Int
    var currentValue: Int
    let setAt: Date
    var achievedAt: Date?

    var isAchieved: Bool { achievedAt != nil }
}
