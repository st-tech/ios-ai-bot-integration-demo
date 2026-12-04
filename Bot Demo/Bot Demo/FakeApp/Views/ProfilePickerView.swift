import SwiftUI

struct ProfilePickerView: View {
    @Environment(UserManager.self) private var userManager
    @Environment(TrainingManager.self) private var trainingManager
    @Environment(SubscriptionManager.self) private var subscriptionManager

    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Image(systemName: "figure.jumprope")
                    .font(.system(size: 48))
                    .foregroundStyle(.tint)
                Text("ParkourPro")
                    .font(.largeTitle.bold())
                Text("Choose a demo profile to get started")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 60)

            VStack(spacing: 16) {
                profileCard(
                    user: DemoData.alex,
                    subtitle: "New user — just joined, no history yet"
                )
                profileCard(
                    user: DemoData.jordan,
                    subtitle: "Returning user — months of training history"
                )
            }
            .padding(.horizontal)

            Spacer()
        }
    }

    private func profileCard(user: ParkourUser, subtitle: String) -> some View {
        Button {
            select(user)
        } label: {
            HStack {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.name).font(.headline).foregroundStyle(.primary)
                    Text(LocalizedStringKey(subtitle)).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private func select(_ user: ParkourUser) {
        subscriptionManager.reset()
        if user.id == DemoData.jordan.id {
            subscriptionManager.subscribe(to: .plus)
        }
        trainingManager.loadData(for: user)
        userManager.selectUser(user)
    }
}
