import SwiftUI

class AppState: ObservableObject {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding = false
    @AppStorage("userName") var userName: String = ""
    @AppStorage("subscriptionTier") var subscriptionTierRaw: String = "free"
    @AppStorage("hasConsentedToCompanion") var hasConsentedToCompanion = false
    @AppStorage("notificationsEnabled") var notificationsEnabled = false
    
    var subscriptionTier: SubscriptionTier {
        get { SubscriptionTier(rawValue: subscriptionTierRaw) ?? .free }
        set { subscriptionTierRaw = newValue.rawValue }
    }
    
    var displayName: String {
        userName.isEmpty ? "dreamer" : userName.lowercased()
    }
}

enum SubscriptionTier: String, CaseIterable {
    case free
    case monthly
    case annual
    case founding
    
    var displayName: String {
        switch self {
        case .free: return "Free"
        case .monthly: return "Monthly"
        case .annual: return "Annual"
        case .founding: return "Founding Dreamer"
        }
    }
    
    var price: String {
        switch self {
        case .free: return "$0"
        case .monthly: return "$9.99/mo"
        case .annual: return "$59.99/yr"
        case .founding: return "$39.99/yr"
        }
    }
    
    var isPremium: Bool { self != .free }
}
