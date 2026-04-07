import SwiftUI

// MARK: - Settings View

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showPaywall = false
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: Space.lg) {
                Text("settings")
                    .font(.system(size: 28, weight: .regular, design: .serif))
                    .foregroundColor(.textPrimary)
                    .padding(.top, Space.md)
                
                // Profile
                settingsSection("profile") {
                    settingsRow(icon: "person", label: "name", value: appState.displayName)
                    settingsRow(icon: "crown", label: "plan", value: appState.subscriptionTier.displayName)
                }
                
                // Subscription
                if !appState.subscriptionTier.isPremium {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("unlock dream")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.textPrimary)
                                Text("unlimited dreams, insights, and more")
                                    .font(DreamTypography.body3)
                                    .foregroundColor(.stardust)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gold)
                        }
                        .padding(Space.md)
                        .background(Color.gold.opacity(0.08))
                        .cornerRadius(Radius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.md)
                                .stroke(Color.gold.opacity(0.2), lineWidth: 1)
                        )
                    }
                }
                
                // Preferences
                settingsSection("preferences") {
                    settingsToggle(icon: "bell", label: "morning reminder", key: "morningReminder")
                    settingsToggle(icon: "moon", label: "evening nudge", key: "eveningNudge")
                    settingsRow(icon: "paintbrush", label: "theme", value: "midnight")
                }
                
                // Data & Privacy
                settingsSection("data & privacy") {
                    settingsRow(icon: "lock.shield", label: "encryption", value: "on")
                    settingsRow(icon: "icloud", label: "cloud sync", value: "off")
                    settingsRow(icon: "arrow.down.doc", label: "export dreams", value: "")
                    settingsRow(icon: "trash", label: "delete all data", value: "", isDestructive: true)
                }
                
                // About
                settingsSection("about") {
                    settingsRow(icon: "doc.text", label: "privacy policy", value: "")
                    settingsRow(icon: "doc.text", label: "terms of service", value: "")
                    settingsRow(icon: "info.circle", label: "version", value: "1.0.0")
                }
                
                Spacer(minLength: 120)
            }
            .padding(.horizontal, Space.md)
        }
        .background(Color.bgDefault)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
    
    private func settingsSection(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Text(title.uppercased())
                .font(DreamTypography.overline)
                .foregroundColor(.stardust)
                .tracking(1.2)
                .padding(.leading, Space.xs)
            
            VStack(spacing: 1) {
                content()
            }
            .background(Color.bgElevated)
            .cornerRadius(Radius.md)
        }
    }
    
    private func settingsRow(icon: String, label: String, value: String, isDestructive: Bool = false) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .light))
                .foregroundColor(isDestructive ? .feedbackError : .stardust)
                .frame(width: 28)
            
            Text(label)
                .font(DreamTypography.body1)
                .foregroundColor(isDestructive ? .feedbackError : .textPrimary)
            
            Spacer()
            
            if !value.isEmpty {
                Text(value)
                    .font(DreamTypography.body2)
                    .foregroundColor(.stardust)
            }
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.stardust.opacity(0.5))
        }
        .padding(.horizontal, Space.md)
        .padding(.vertical, 14)
    }
    
    private func settingsToggle(icon: String, label: String, key: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .light))
                .foregroundColor(.stardust)
                .frame(width: 28)
            
            Text(label)
                .font(DreamTypography.body1)
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Toggle("", isOn: .constant(false))
                .tint(.gold)
        }
        .padding(.horizontal, Space.md)
        .padding(.vertical, 10)
    }
}

// MARK: - Dream Card Component

struct DreamCard: View {
    let dream: DreamEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            // Title row
            HStack(alignment: .top) {
                Text(dream.emotion.emoji)
                    .font(.system(size: 16))
                
                Text(dream.preview)
                    .font(.system(size: 16, weight: .regular, design: .serif))
                    .foregroundColor(.textPrimary)
                    .lineLimit(2)
                
                Spacer()
                
                if dream.isFragment {
                    Text("fragment")
                        .font(DreamTypography.subtext)
                        .foregroundColor(.stardust)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.twilight)
                        .cornerRadius(4)
                }
            }
            
            // Tags
            if !dream.tags.isEmpty {
                HStack(spacing: 6) {
                    ForEach(dream.tags.prefix(3), id: \.self) { tag in
                        Text("#\(tag)")
                            .font(DreamTypography.buttonSmall)
                            .foregroundColor(.nebula)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.nebula.opacity(0.12))
                            .cornerRadius(Radius.sm)
                    }
                    
                    if dream.tags.count > 3 {
                        Text("+\(dream.tags.count - 3)")
                            .font(DreamTypography.subtext)
                            .foregroundColor(.stardust)
                    }
                }
            }
            
            // Metadata
            HStack {
                Text(dream.createdAt, style: .date)
                    .font(DreamTypography.subtext)
                    .foregroundColor(.stardust)
                
                Text("\u{00B7}")
                    .foregroundColor(.stardust)
                
                Text(dream.createdAt, style: .time)
                    .font(DreamTypography.subtext)
                    .foregroundColor(.stardust)
            }
        }
        .padding(Space.md)
        .background(Color.bgElevated)
        .cornerRadius(Radius.md)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.md)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            if dream.isStarred {
                Rectangle()
                    .fill(Color.gold)
                    .frame(width: 3)
                    .cornerRadius(1.5)
                    .padding(.vertical, 8)
            }
        }
    }
}
