import SwiftUI

@main
struct DreamApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var dreamStore = DreamStore()
    @StateObject private var companionVM = CompanionViewModel()
    
    var body: some Scene {
        WindowGroup {
            if appState.hasCompletedOnboarding {
                MainTabView()
                    .environmentObject(appState)
                    .environmentObject(dreamStore)
                    .environmentObject(companionVM)
                    .preferredColorScheme(.dark)
            } else {
                OnboardingView()
                    .environmentObject(appState)
                    .preferredColorScheme(.dark)
            }
        }
    }
}
