import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .home
    @State private var showDreamEntry = false
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var dreamStore: DreamStore
    
    enum Tab { case home, companion, journal }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Content
            Group {
                switch selectedTab {
                case .home:
                    HomeView(showDreamEntry: $showDreamEntry)
                case .companion:
                    CompanionChatView()
                case .journal:
                    JournalView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom Tab Bar
            customTabBar
        }
        .background(Color.bgDefault)
        .ignoresSafeArea(.keyboard)
        .sheet(isPresented: $showDreamEntry) {
            DreamEntryView()
        }
    }
    
    // MARK: - Custom Tab Bar
    // 3 tabs: Home, Companion (center, elevated), Journal
    // Height: 83pt including safe area
    
    private var customTabBar: some View {
        HStack(spacing: 0) {
            // Home Tab
            tabButton(
                icon: "moon.stars",
                label: "home",
                tab: .home
            )
            
            // Center Companion Tab (elevated, branded)
            Button {
                if appState.hasConsentedToCompanion {
                    selectedTab = .companion
                } else {
                    // Show consent modal
                    selectedTab = .companion
                }
            } label: {
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .fill(
                                selectedTab == .companion
                                ? LinearGradient(colors: [.gold, .gold.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                : LinearGradient(colors: [.twilight, .twilight.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .frame(width: 52, height: 52)
                            .overlay(
                                Circle()
                                    .stroke(Color.gold.opacity(selectedTab == .companion ? 0.6 : 0.2), lineWidth: 2)
                            )
                            .shadow(color: selectedTab == .companion ? .gold.opacity(0.3) : .clear, radius: 8, y: 2)
                        
                        Image(systemName: "sparkles")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(selectedTab == .companion ? .midnight : .gold)
                    }
                    .offset(y: -12)
                    
                    Text("companion")
                        .font(.system(size: 10, weight: .regular, design: .serif))
                        .foregroundColor(selectedTab == .companion ? .gold : .stardust)
                        .offset(y: -12)
                }
            }
            .frame(maxWidth: .infinity)
            
            // Journal Tab
            tabButton(
                icon: "book.closed",
                label: "journal",
                tab: .journal
            )
        }
        .padding(.horizontal, Space.md)
        .padding(.top, Space.sm)
        .padding(.bottom, Space.xl)
        .background(
            Color.bgElevated
                .overlay(
                    Rectangle()
                        .fill(Color.white.opacity(0.05))
                        .frame(height: 1),
                    alignment: .top
                )
        )
    }
    
    private func tabButton(icon: String, label: String, tab: Tab) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.3)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .light))
                    .foregroundColor(selectedTab == tab ? .gold : .stardust)
                
                Text(label)
                    .font(.system(size: 10, weight: .regular, design: .serif))
                    .foregroundColor(selectedTab == tab ? .gold : .stardust)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
