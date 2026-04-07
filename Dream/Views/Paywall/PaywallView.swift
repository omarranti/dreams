import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var selectedPlan: PlanOption = .annual
    
    enum PlanOption { case monthly, annual, founding }
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: Space.lg) {
                // Close button
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.stardust)
                            .frame(width: 32, height: 32)
                    }
                }
                .padding(.top, Space.sm)
                
                // Header
                VStack(spacing: Space.sm) {
                    Text("\u{263E}")
                        .font(.system(size: 40))
                        .foregroundColor(.gold)
                    
                    Text("unlock your full dream life")
                        .font(.system(size: 24, weight: .regular, design: .serif))
                        .foregroundColor(.ink)
                        .multilineTextAlignment(.center)
                    
                    Text("unlimited dreams. deeper insights. your complete archive.")
                        .font(DreamTypography.body1)
                        .foregroundColor(.stardust)
                        .multilineTextAlignment(.center)
                }
                .padding(.bottom, Space.md)
                
                // Feature comparison
                featureList
                
                // Plan cards
                VStack(spacing: Space.md) {
                    // Annual (Best Value - lead with this)
                    planCard(
                        plan: .annual,
                        title: "annual",
                        price: "$59.99/yr",
                        subtitle: "$5.00/mo",
                        badge: "best value",
                        trial: "14-day free trial"
                    )
                    
                    // Monthly
                    planCard(
                        plan: .monthly,
                        title: "monthly",
                        price: "$9.99/mo",
                        subtitle: nil,
                        badge: nil,
                        trial: "14-day free trial"
                    )
                    
                    // Founding Dreamer
                    planCard(
                        plan: .founding,
                        title: "founding dreamer",
                        price: "$39.99/yr",
                        subtitle: "exclusive early supporter pricing",
                        badge: "limited",
                        trial: nil // immediate charge, NO trial
                    )
                }
                
                // CTA
                Button {
                    // StoreKit purchase flow
                    appState.subscriptionTier = tierFor(selectedPlan)
                    dismiss()
                } label: {
                    Text(ctaCopy)
                        .font(DreamTypography.buttonLarge)
                        .foregroundColor(.cloud)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.midnight)
                        .cornerRadius(Radius.lg)
                }
                .padding(.top, Space.sm)
                
                // Auto-renewal disclosure (required by App Store)
                Text(disclosureCopy)
                    .font(DreamTypography.subtext)
                    .foregroundColor(.stardust)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Space.md)
                
                // Restore purchases
                Button("restore purchase") {
                    // StoreKit restore
                }
                .font(DreamTypography.body3)
                .foregroundColor(.textTertiary)
                
                Spacer(minLength: Space.xxl)
            }
            .padding(.horizontal, Space.lg)
        }
        .background(
            DreamGradients.warmPaywall.ignoresSafeArea()
        )
    }
    
    // MARK: - Feature List
    
    private var featureList: some View {
        VStack(spacing: 12) {
            featureRow("unlimited dream entries")
            featureRow("unlimited companion conversations")
            featureRow("full journal history & archive")
            featureRow("advanced pattern insights & themes")
            featureRow("voice dream capture")
            featureRow("pdf & text export")
        }
        .padding(.vertical, Space.md)
    }
    
    private func featureRow(_ text: String) -> some View {
        HStack(spacing: Space.sm) {
            Image(systemName: "checkmark")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.gold)
            
            Text(text)
                .font(DreamTypography.body2)
                .foregroundColor(.ink)
            
            Spacer()
        }
    }
    
    // MARK: - Plan Card
    
    private func planCard(plan: PlanOption, title: String, price: String, subtitle: String?, badge: String?, trial: String?) -> some View {
        let isSelected = selectedPlan == plan
        
        return Button {
            withAnimation(.easeOut(duration: 0.2)) {
                selectedPlan = plan
            }
        } label: {
            VStack(alignment: .leading, spacing: Space.sm) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.ink)
                        
                        if let subtitle = subtitle {
                            Text(subtitle)
                                .font(DreamTypography.body3)
                                .foregroundColor(.stardust)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(price)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.ink)
                        
                        if let trial = trial {
                            Text(trial)
                                .font(DreamTypography.subtext)
                                .foregroundColor(.stardust)
                        } else if plan == .founding {
                            Text("pay now")
                                .font(DreamTypography.subtext)
                                .foregroundColor(.stardust)
                        }
                    }
                }
                
                if let badge = badge {
                    Text(badge.uppercased())
                        .font(.system(size: 9, weight: .bold))
                        .tracking(0.8)
                        .foregroundColor(plan == .founding ? .cloud : .ink)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(plan == .founding ? Color.nebula : Color.gold)
                        .cornerRadius(4)
                }
            }
            .padding(Space.md)
            .background(Color.white)
            .cornerRadius(Radius.md)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md)
                    .stroke(isSelected ? Color.gold : Color.clear, lineWidth: isSelected ? 2.5 : 0)
            )
            .shadow(color: isSelected ? Color.gold.opacity(0.2) : Color.clear, radius: 8, y: 2)
            .shadowSm()
        }
    }
    
    // MARK: - Copy
    
    private var ctaCopy: String {
        switch selectedPlan {
        case .monthly, .annual: return "start your free trial"
        case .founding: return "become a founding dreamer"
        }
    }
    
    private var disclosureCopy: String {
        switch selectedPlan {
        case .monthly:
            return "after your 14-day free trial, you'll be charged $9.99/month. cancel anytime. subscription automatically renews unless cancelled at least 24 hours before the end of the current period."
        case .annual:
            return "after your 14-day free trial, you'll be charged $59.99/year. cancel anytime. subscription automatically renews unless cancelled at least 24 hours before the end of the current period."
        case .founding:
            return "you'll be charged $39.99 now for one year of dream. this is a special founding supporter rate. subscription automatically renews at $59.99/year unless cancelled."
        }
    }
    
    private func tierFor(_ plan: PlanOption) -> SubscriptionTier {
        switch plan {
        case .monthly: return .monthly
        case .annual: return .annual
        case .founding: return .founding
        }
    }
}
