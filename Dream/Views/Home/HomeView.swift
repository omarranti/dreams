import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var dreamStore: DreamStore
    @Binding var showDreamEntry: Bool
    @State private var showQuote = true
    @State private var reflectionText = ""
    @State private var animateRing = false
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: Space.lg) {
                // 1. Top Bar
                topBar
                
                // 2. Daily Quote Card (dismissible)
                if showQuote {
                    dailyQuoteCard
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .top)),
                            removal: .opacity.combined(with: .scale(scale: 0.95))
                        ))
                }
                
                // 3. Dream Ring Visualization
                dreamRing
                
                // 4. Daily Reflection Card
                reflectionCard
                
                // 5. Companion Entry Point
                companionEntryCard
                
                Spacer(minLength: 120) // Tab bar clearance
            }
            .padding(.horizontal, Space.md)
        }
        .background(Color.bgDefault)
    }
    
    // MARK: - Top Bar
    // Left: greeting + avatar. Right: settings gear
    
    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("hey, \(appState.displayName)")
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .foregroundColor(.textPrimary)
            }
            
            Spacer()
            
            NavigationLink(destination: SettingsView()) {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .light))
                    .foregroundColor(.stardust)
            }
        }
        .padding(.top, Space.md)
    }
    
    // MARK: - Daily Quote
    
    private var dailyQuoteCard: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            HStack {
                Text("NIGHTLY THOUGHT")
                    .font(DreamTypography.overline)
                    .foregroundColor(.gold)
                    .tracking(1.2)
                
                Spacer()
                
                Button {
                    withAnimation(.easeOut(duration: 0.3)) { showQuote = false }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.stardust)
                }
            }
            
            Text("\"\(DailyQuote.today.text)\"")
                .font(.system(size: 14, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
                .italic()
                .lineSpacing(4)
        }
        .padding(Space.md)
        .background(Color.bgElevated)
        .cornerRadius(Radius.md)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.md)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
    
    // MARK: - Dream Ring
    
    private var dreamRing: some View {
        VStack(spacing: Space.md) {
            ZStack {
                // Outer ring background
                Circle()
                    .stroke(Color.twilight, lineWidth: 8)
                    .frame(width: 200, height: 200)
                
                // Progress ring (fills based on weekly dreams)
                Circle()
                    .trim(from: 0, to: animateRing ? ringProgress : 0)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [.themeWater, .nebula, .themeFire, .gold, .themeWater]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                
                // Inner content
                VStack(spacing: 6) {
                    if dreamStore.dreams.isEmpty {
                        Text("your first dream is\nwaiting to be remembered")
                            .font(.system(size: 12, weight: .regular, design: .serif))
                            .foregroundColor(.stardust)
                            .multilineTextAlignment(.center)
                    } else {
                        Text("\(dreamStore.dreamsThisWeek)")
                            .font(.system(size: 36, weight: .regular, design: .serif))
                            .foregroundColor(.textPrimary)
                        
                        Text("dreams this week")
                            .font(DreamTypography.subtext)
                            .foregroundColor(.stardust)
                    }
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
                    animateRing = true
                }
            }
            
            // Prompt text
            Text(dreamStore.dreams.isEmpty
                 ? "tonight holds something worth noticing"
                 : dreamStore.lastDreamTimeAgo)
                .font(DreamTypography.body2)
                .foregroundColor(.stardust)
            
            // CTA
            Button {
                showDreamEntry = true
            } label: {
                Text("let's capture tonight")
                    .font(DreamTypography.buttonLarge)
                    .foregroundColor(.midnight)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Space.md)
                    .background(Color.gold)
                    .cornerRadius(Radius.lg)
            }
            .padding(.horizontal, Space.xl)
        }
        .padding(.vertical, Space.lg)
    }
    
    private var ringProgress: CGFloat {
        let weekly = CGFloat(dreamStore.dreamsThisWeek)
        return min(weekly / 7.0, 1.0)
    }
    
    // MARK: - Reflection Card
    
    private var reflectionCard: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Text("before you sleep")
                .font(.system(size: 18, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
            
            Text("what's on your mind as the day ends?")
                .font(DreamTypography.body2)
                .foregroundColor(.stardust)
            
            HStack(spacing: Space.sm) {
                TextField("", text: $reflectionText, prompt: Text("start typing...").foregroundColor(.textTertiary))
                    .font(DreamTypography.body1)
                    .foregroundColor(.textPrimary)
                    .padding(Space.md)
                    .background(Color.bgInput.opacity(0.1))
                    .cornerRadius(Radius.md)
                
                if !reflectionText.isEmpty {
                    Button {
                        let reflection = Reflection(content: reflectionText)
                        dreamStore.saveReflection(reflection)
                        reflectionText = ""
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.gold)
                    }
                }
            }
        }
        .padding(Space.md)
        .background(Color.bgElevated)
        .cornerRadius(Radius.md)
    }
    
    // MARK: - Companion Entry Card
    
    private var companionEntryCard: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            HStack(spacing: Space.sm) {
                Image(systemName: "sparkles")
                    .foregroundColor(.gold)
                
                Text("need to talk?")
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .foregroundColor(.textPrimary)
            }
            
            Text("explore your dreams in a safe space")
                .font(DreamTypography.body2)
                .foregroundColor(.stardust)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Space.md)
        .background(Color.bgElevated)
        .cornerRadius(Radius.md)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.md)
                .stroke(Color.gold.opacity(0.15), lineWidth: 1)
        )
    }
}
