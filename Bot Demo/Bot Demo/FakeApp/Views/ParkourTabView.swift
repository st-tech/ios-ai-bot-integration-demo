import SwiftUI

struct ParkourTabView: View {
    @Environment(NavigationManager.self) private var navigationManager

    var body: some View {
        @Bindable var navigationManager = navigationManager
        TabView(selection: $navigationManager.selectedTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(ParkourTab.home)
            MovesView()
                .tabItem { Label("Moves", systemImage: "figure.jumprope") }
                .tag(ParkourTab.moves)
            TutorialsView()
                .tabItem { Label("Tutorials", systemImage: "play.rectangle.fill") }
                .tag(ParkourTab.tutorials)
            GoalsView()
                .tabItem { Label("Goals", systemImage: "target") }
                .tag(ParkourTab.goals)
        }
        .fullScreenCover(item: $navigationManager.paywallReason) { reason in
            PaywallView(reason: reason)
        }
    }
}
