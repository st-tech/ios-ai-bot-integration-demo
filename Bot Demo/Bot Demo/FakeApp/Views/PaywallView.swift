import SwiftUI

struct PaywallView: View {
    let reason: PaywallReason

    @Environment(\.dismiss) private var dismiss
    @Environment(SubscriptionManager.self) private var subscriptionManager

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(.yellow)
                        Text("Go Premium")
                            .font(.title.bold())
                        Text(LocalizedStringKey(reason.message))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.top, 24)

                    VStack(spacing: 16) {
                        ForEach(subscriptionManager.plans) { plan in
                            planCard(plan)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func planCard(_ plan: SubscriptionPlanOption) -> some View {
        let isCurrent = plan.tier == subscriptionManager.currentPlan
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(plan.displayName)
                    .font(.headline)
                Spacer()
                Text(LocalizedStringKey(plan.priceString))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if plan.unlockedFeatures.isEmpty {
                Text("Basic training tracking")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(plan.unlockedFeatures).sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { feature in
                    Label(LocalizedStringKey(feature.rawValue), systemImage: "checkmark")
                        .font(.caption)
                }
            }
            Button {
                subscriptionManager.subscribe(to: plan.tier)
                dismiss()
            } label: {
                Text(isCurrent ? "Current Plan" : "Choose \(plan.displayName)")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isCurrent)
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
