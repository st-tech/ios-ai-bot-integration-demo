import SwiftUI

struct ProfileView: View {
    @Environment(UserManager.self) private var userManager
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(NavigationManager.self) private var navigationManager

    var body: some View {
        List {
            if let user = userManager.currentUser {
                Section("Profile") {
                    LabeledContent("Name", value: user.name)
                    LabeledContent("Age", value: "\(user.age)")
                    LabeledContent("Gender") {
                        Text(LocalizedStringKey(user.gender))
                    }
                    LabeledContent("Training since", value: user.joinDate.formatted(date: .abbreviated, time: .omitted))
                }
            }
            Section("Subscription") {
                LabeledContent("Current plan", value: subscriptionManager.currentPlanOption.displayName)
                Button("Manage Subscription") {
                    navigationManager.presentPaywall(.general)
                }
            }
            Section {
                Button("Switch Demo User", role: .destructive) {
                    userManager.reset()
                }
            }
        }
        .navigationTitle("Profile")
    }
}
