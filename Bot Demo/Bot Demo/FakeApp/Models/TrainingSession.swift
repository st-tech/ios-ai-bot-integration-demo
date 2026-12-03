import Foundation

struct TrainingSession: Identifiable, Equatable {
    let id: String
    let date: Date
    let moveId: String
    let attempts: Int
    let successes: Int
    let notes: String
}
