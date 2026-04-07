import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0
    @State private var nameInput = ""
    
    var body: some View {
        ZStack {
            Color.bgDefault.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("skip") {
                        completeOnboarding()
                    }
                    .font(DreamTypography.buttonSmall)
                    .foregroundColor(.stardust)
                    .padding(.trailing, Space.lg)
                    .padding(.top, Space.md)
                }
                
                // Pages
                TabView(selection: $currentPage) {
                    welcomePage.tag(0)
                    howItWorksPage.tag(1)
                    namePage.tag(2)
                    firstDreamPage.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.4), value: currentPage)
                
                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<4) { index in
                        Circle()
                            .fill(index == currentPage ? Color.gold : Color.stardust.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .animation(.easeOut(duration: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, Space.xl)
                
                // Continue button
                Button {
                    if currentPage < 3 {
                        currentPage += 1
                    } else {
                        completeOnboarding()
                    }
                } label: {
                    Text(currentPage == 3 ? "begin" : "continue")
                        .font(DreamTypography.buttonLarge)
                        .foregroundColor(.midnight)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Space.md)
                        .background(Color.gold)
                        .cornerRadius(Radius.lg)
                }
                .padding(.horizontal, Space.xl)
                .padding(.bottom, Space.xxl)
            }
        }
    }
    
    // MARK: - Page 1: Welcome
    
    private var welcomePage: some View {
        VStack(spacing: Space.lg) {
            Spacer()
            
            Text("\u{263E}")
                .font(.system(size: 64))
                .foregroundColor(.gold)
            
            Text("your dreams have\nsomething to say")
                .font(.system(size: 32, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            
            Text("dream is a private space to remember, reflect,\nand discover what your subconscious is telling you.")
                .font(DreamTypography.body1)
                .foregroundColor(.stardust)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
            
            Spacer()
        }
        .padding(.horizontal, Space.xl)
    }
    
    // MARK: - Page 2: How It Works
    
    private var howItWorksPage: some View {
        VStack(spacing: Space.xxl) {
            Spacer()
            
            VStack(spacing: Space.xl) {
                featureRow(
                    icon: "mic",
                    title: "capture",
                    description: "log dreams by voice or text the moment you wake up"
                )
                
                featureRow(
                    icon: "sparkles",
                    title: "explore",
                    description: "your companion helps you reflect through gentle conversation"
                )
                
                featureRow(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "discover",
                    description: "patterns and themes emerge naturally over time"
                )
            }
            
            Spacer()
        }
        .padding(.horizontal, Space.xl)
    }
    
    private func featureRow(icon: String, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: Space.md) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .light))
                .foregroundColor(.gold)
                .frame(width: 44, height: 44)
                .background(Color.gold.opacity(0.1))
                .cornerRadius(Radius.sm)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .foregroundColor(.textPrimary)
                
                Text(description)
                    .font(DreamTypography.body2)
                    .foregroundColor(.stardust)
                    .lineSpacing(2)
            }
        }
    }
    
    // MARK: - Page 3: Name
    
    private var namePage: some View {
        VStack(spacing: Space.lg) {
            Spacer()
            
            Text("what should we call you?")
                .font(.system(size: 24, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
            
            TextField("", text: $nameInput, prompt: Text("your name").foregroundColor(.textTertiary))
                .font(.system(size: 20, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.vertical, Space.md)
                .overlay(
                    Rectangle()
                        .fill(Color.gold.opacity(0.3))
                        .frame(height: 1),
                    alignment: .bottom
                )
                .padding(.horizontal, Space.xxl)
            
            Text("this is just for us. you can change it later.")
                .font(DreamTypography.body3)
                .foregroundColor(.textTertiary)
            
            Spacer()
        }
        .padding(.horizontal, Space.xl)
    }
    
    // MARK: - Page 4: First Dream Prompt
    
    private var firstDreamPage: some View {
        VStack(spacing: Space.lg) {
            Spacer()
            
            Image(systemName: "moon.stars")
                .font(.system(size: 44, weight: .light))
                .foregroundColor(.gold.opacity(0.6))
            
            Text("do you remember\nlast night's dream?")
                .font(.system(size: 28, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            
            Text("if you do, great. if not, that's okay too.\nthe practice of paying attention is what matters.")
                .font(DreamTypography.body1)
                .foregroundColor(.stardust)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
            
            Spacer()
        }
        .padding(.horizontal, Space.xl)
    }
    
    // MARK: - Actions
    
    private func completeOnboarding() {
        if !nameInput.isEmpty {
            appState.userName = nameInput
        }
        withAnimation {
            appState.hasCompletedOnboarding = true
        }
    }
}
