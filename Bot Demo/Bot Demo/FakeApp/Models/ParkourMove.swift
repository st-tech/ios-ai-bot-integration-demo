import Foundation

enum MoveCategory: String, CaseIterable {
    case vault = "Vault"
    case roll = "Roll"
    case jump = "Jump"
    case balance = "Balance"
    case climb = "Climb"
}

enum MoveDifficulty: String, CaseIterable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
}

struct ParkourMove: Identifiable, Equatable {
    let id: String
    let name: String
    let category: MoveCategory
    let difficulty: MoveDifficulty
    let description: String
    let iconSystemName: String
}
