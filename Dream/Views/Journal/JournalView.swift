import SwiftUI

struct JournalView: View {
    @EnvironmentObject var dreamStore: DreamStore
    @State private var selectedFilter: String? = nil
    @State private var selectedDate: Date? = nil
    @State private var showAllDreams = false
    
    private let filters = ["recurring", "vivid", "nightmare", "lucid", "peaceful", "surreal"]
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: Space.lg) {
                    // Header
                    Text("how are you dreaming?")
                        .font(.system(size: 28, weight: .regular, design: .serif))
                        .foregroundColor(.textPrimary)
                        .padding(.horizontal, Space.md)
                        .padding(.top, Space.md)
                    
                    // Theme filter chips (horizontal scroll)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Space.sm) {
                            ForEach(filters, id: \.self) { filter in
                                FilterChip(
                                    label: filter,
                                    isSelected: selectedFilter == filter,
                                    action: {
                                        withAnimation(.easeOut(duration: 0.2)) {
                                            selectedFilter = selectedFilter == filter ? nil : filter
                                        }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, Space.md)
                    }
                    
                    // Stats row
                    HStack {
                        HStack(spacing: Space.xs) {
                            Text("\(dreamStore.dreamsThisMonth)")
                                .font(.system(size: 24, weight: .regular, design: .serif))
                                .foregroundColor(.gold)
                            
                            Text("dreams this month")
                                .font(DreamTypography.body2)
                                .foregroundColor(.stardust)
                        }
                        
                        Spacer()
                        
                        if dreamStore.streak.currentCount > 0 {
                            HStack(spacing: 4) {
                                Text("\u{263E}")
                                    .font(.system(size: 14))
                                Text("\(dreamStore.streak.currentCount)")
                                    .font(DreamTypography.buttonSmall)
                                    .foregroundColor(.gold)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.gold.opacity(0.12))
                            .cornerRadius(Radius.sm)
                        }
                    }
                    .padding(.horizontal, Space.md)
                    
                    // Calendar Heatmap
                    calendarHeatmap
                        .padding(.horizontal, Space.md)
                    
                    // Legend
                    HStack(spacing: Space.md) {
                        ForEach([DreamTheme.water, .nature, .fire, .surreal, .neutral], id: \.rawValue) { theme in
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(theme.color)
                                    .frame(width: 8, height: 8)
                                Text(theme.rawValue)
                                    .font(DreamTypography.subtext)
                                    .foregroundColor(.stardust)
                            }
                        }
                    }
                    .padding(.horizontal, Space.md)
                    
                    // Recent Dreams
                    VStack(alignment: .leading, spacing: Space.md) {
                        HStack {
                            Text("recent dreams")
                                .font(.system(size: 18, weight: .regular, design: .serif))
                                .foregroundColor(.textPrimary)
                            
                            Spacer()
                            
                            if dreamStore.dreams.count > 5 {
                                Button("view all") {
                                    showAllDreams = true
                                }
                                .font(DreamTypography.buttonSmall)
                                .foregroundColor(.gold)
                            }
                        }
                        
                        if filteredDreams.isEmpty {
                            emptyState
                        } else {
                            ForEach(filteredDreams.prefix(5)) { dream in
                                DreamCard(dream: dream)
                            }
                        }
                    }
                    .padding(.horizontal, Space.md)
                    
                    Spacer(minLength: 120)
                }
            }
            .background(Color.bgDefault)
            .navigationBarHidden(true)
        }
    }
    
    private var filteredDreams: [DreamEntry] {
        dreamStore.filteredDreams(tag: selectedFilter)
    }
    
    // MARK: - Calendar Heatmap
    
    private var calendarHeatmap: some View {
        let calendar = Calendar.current
        let today = Date()
        let days = (0..<28).reversed().map { calendar.date(byAdding: .day, value: -$0, to: today)! }
        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
        
        return VStack(alignment: .leading, spacing: Space.sm) {
            // Day labels
            HStack(spacing: 0) {
                ForEach(["m", "t", "w", "t", "f", "s", "s"], id: \.self) { day in
                    Text(day)
                        .font(DreamTypography.subtext)
                        .foregroundColor(.stardust)
                        .frame(maxWidth: .infinity)
                }
            }
            
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(days, id: \.self) { date in
                    let theme = dreamStore.dominantTheme(for: date)
                    let isToday = calendar.isDateInToday(date)
                    
                    Button {
                        selectedDate = date
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(theme?.color.opacity(0.7) ?? Color.twilight.opacity(0.3))
                                .frame(height: 32)
                            
                            Text("\(calendar.component(.day, from: date))")
                                .font(DreamTypography.subtext)
                                .foregroundColor(theme != nil ? .white : .stardust)
                            
                            if isToday {
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color.gold, lineWidth: 1.5)
                            }
                        }
                    }
                }
            }
        }
        .padding(Space.md)
        .background(Color.bgElevated)
        .cornerRadius(Radius.md)
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: Space.md) {
            Text("\u{263E}")
                .font(.system(size: 40))
                .foregroundColor(.stardust)
            
            Text("your dream journal is a blank page.\nthat's not a bad thing.")
                .font(DreamTypography.body1)
                .foregroundColor(.stardust)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Space.xxl)
    }
}

// MARK: - Filter Chip Component

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(label)
                .font(DreamTypography.buttonSmall)
                .foregroundColor(isSelected ? .nebula : .stardust)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    isSelected
                    ? Color.nebula.opacity(0.15)
                    : Color.twilight.opacity(0.5)
                )
                .cornerRadius(Radius.sm)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .stroke(isSelected ? Color.nebula.opacity(0.3) : Color.clear, lineWidth: 1)
                )
        }
    }
}
