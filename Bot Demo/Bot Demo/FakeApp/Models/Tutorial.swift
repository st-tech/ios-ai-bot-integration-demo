import Foundation

struct Tutorial: Identifiable, Equatable {
    let id: String
    let moveId: String
    let title: String
    let summary: String
    let steps: [String]
    let isPremium: Bool
}
