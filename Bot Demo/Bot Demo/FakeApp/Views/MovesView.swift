import SwiftUI

struct MovesView: View {
    @Environment(TrainingManager.self) private var trainingManager
    @Environment(NavigationManager.self) private var navigationManager

    var body: some View {
        @Bindable var navigationManager = navigationManager
        NavigationStack(path: $navigationManager.movesPath) {
            List {
                ForEach(MoveCategory.allCases, id: \.self) { category in
                    let movesInCategory = trainingManager.moves.filter { $0.category == category }
                    if !movesInCategory.isEmpty {
                        Section(LocalizedStringKey(category.rawValue)) {
                            ForEach(movesInCategory) { move in
                                NavigationLink(value: MovesRoute.detail(move.id)) {
                                    moveRow(move)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Moves")
            .navigationDestination(for: MovesRoute.self) { route in
                switch route {
                case .detail(let moveId):
                    if let move = trainingManager.move(id: moveId) {
                        MoveDetailView(move: move)
                    }
                }
            }
        }
    }

    private func moveRow(_ move: ParkourMove) -> some View {
        HStack {
            Image(systemName: move.iconSystemName)
                .foregroundStyle(.tint)
                .frame(width: 28)
            VStack(alignment: .leading) {
                Text(LocalizedStringKey(move.name))
                Text(LocalizedStringKey(move.difficulty.rawValue))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
