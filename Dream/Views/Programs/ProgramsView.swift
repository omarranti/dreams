import SwiftUI

// MARK: - Dream Programs (Multi-Day Guided Tracks)
// Adapted from Therma's Programs/Courses pattern.
// Structured multi-day tracks for building dream recall, lucid dreaming skills, etc.

// MARK: - Models

struct DreamProgram: Identifiable, Codable {
    let id: UUID
    let title: String
    let subtitle: String
    let lengthDays: Int
    let isPremium: Bool
    let steps: [ProgramStep]
    let icon: String
    
    var progressLabel: String {
        "\(lengthDays)-day program"
    }
}

struct ProgramStep: Identifiable, Codable {
    let id: UUID
    let dayIndex: Int
    let title: String
    let description: String
    let activity: StepActivity
    let durationMinutes: Int
}

enum StepActivity: String, Codable {
    case journalPrompt  = "journal"
    case breathwork     = "breathwork"
    case audio          = "audio"
    case reading        = "reading"
    case reflection     = "reflection"
    case practice       = "practice"
    
    var icon: String {
        switch self {
        case .journalPrompt: return "pencil.line"
        case .breathwork:    return "wind"
        case .audio:         return "headphones"
        case .reading:       return "book"
        case .reflection:    return "text.bubble"
        case .practice:      return "sparkles"
        }
    }
}

struct ProgramProgress: Codable {
    var programId: UUID
    var currentDay: Int
    var completedDays: Set<Int>
    var lastAccessedAt: Date
    var isComplete: Bool {
        completedDays.count >= totalDays
    }
    var totalDays: Int = 7
}

// MARK: - Seed Programs

struct ProgramLibrary {
    
    static let dreamRecall = DreamProgram(
        id: UUID(),
        title: "dream recall",
        subtitle: "build the foundation of remembering your dreams every morning",
        lengthDays: 7,
        isPremium: false,
        steps: [
            ProgramStep(id: UUID(), dayIndex: 1, title: "set your intention", description: "before sleep tonight, repeat: 'i will remember my dreams.' place your journal within reach.", activity: .reflection, durationMinutes: 5),
            ProgramStep(id: UUID(), dayIndex: 2, title: "the waking window", description: "when you first wake, don't move. keep your eyes closed. let the dream come back to you before reaching for anything.", activity: .practice, durationMinutes: 5),
            ProgramStep(id: UUID(), dayIndex: 3, title: "fragment capture", description: "even a single image counts. write down whatever you remember, no matter how small.", activity: .journalPrompt, durationMinutes: 10),
            ProgramStep(id: UUID(), dayIndex: 4, title: "the body scan", description: "use tonight's body scan to transition slowly into sleep. awareness at the edge is where recall begins.", activity: .audio, durationMinutes: 15),
            ProgramStep(id: UUID(), dayIndex: 5, title: "pattern day", description: "look at your entries so far. any repeating images, feelings, or places? name one pattern.", activity: .reflection, durationMinutes: 10),
            ProgramStep(id: UUID(), dayIndex: 6, title: "the detail layer", description: "today, go deeper. colors, textures, sounds, dialogue. write the dream like a scene, not a summary.", activity: .journalPrompt, durationMinutes: 15),
            ProgramStep(id: UUID(), dayIndex: 7, title: "the practice is yours", description: "review your week. you've built a muscle. the habit is now yours to keep.", activity: .reflection, durationMinutes: 10),
        ],
        icon: "brain.head.profile"
    )
    
    static let lucidDreaming = DreamProgram(
        id: UUID(),
        title: "lucid dreaming",
        subtitle: "learn to recognize you're dreaming while inside the dream",
        lengthDays: 10,
        isPremium: true,
        steps: [
            ProgramStep(id: UUID(), dayIndex: 1, title: "what is lucidity?", description: "understanding the difference between dreaming and knowing you're dreaming. the awareness gap.", activity: .reading, durationMinutes: 8),
            ProgramStep(id: UUID(), dayIndex: 2, title: "reality checks", description: "start performing reality checks during the day. look at your hands. count your fingers. read text twice.", activity: .practice, durationMinutes: 5),
            ProgramStep(id: UUID(), dayIndex: 3, title: "dream signs", description: "review your journal for recurring impossible things. these are your dream signs. learn to spot them.", activity: .reflection, durationMinutes: 10),
            ProgramStep(id: UUID(), dayIndex: 4, title: "MILD technique", description: "mnemonic induction: as you fall asleep, visualize your last dream and imagine becoming lucid within it.", activity: .audio, durationMinutes: 12),
            ProgramStep(id: UUID(), dayIndex: 5, title: "the wake-back method", description: "set an alarm for 5 hours after sleep. wake briefly, review dreams, then return to sleep with lucid intention.", activity: .practice, durationMinutes: 10),
            ProgramStep(id: UUID(), dayIndex: 6, title: "stabilization", description: "if you become lucid, the dream may fade. learn to stabilize: rub your hands, spin slowly, engage your senses.", activity: .reading, durationMinutes: 8),
            ProgramStep(id: UUID(), dayIndex: 7, title: "setting dream goals", description: "what do you want to do in a lucid dream? fly? ask a dream character a question? set a simple goal.", activity: .journalPrompt, durationMinutes: 10),
            ProgramStep(id: UUID(), dayIndex: 8, title: "the hypnagogic edge", description: "practice hovering at the edge of sleep. notice the images that form. this is the gateway.", activity: .audio, durationMinutes: 20),
            ProgramStep(id: UUID(), dayIndex: 9, title: "your dream practice", description: "combine everything: reality checks by day, MILD by night, journal every morning.", activity: .practice, durationMinutes: 10),
            ProgramStep(id: UUID(), dayIndex: 10, title: "the dreamer's path", description: "lucidity isn't a destination. it's a relationship with your own awareness. the practice continues.", activity: .reflection, durationMinutes: 10),
        ],
        icon: "eye"
    )
    
    static let allPrograms: [DreamProgram] = [dreamRecall, lucidDreaming]
}

// MARK: - Programs View

struct ProgramsView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedProgram: DreamProgram? = nil
    @State private var showPaywall = false
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: Space.lg) {
                Text("dream programs")
                    .font(.system(size: 28, weight: .regular, design: .serif))
                    .foregroundColor(.textPrimary)
                    .padding(.horizontal, Space.md)
                    .padding(.top, Space.md)
                
                Text("structured paths to deepen your dream life")
                    .font(DreamTypography.body2)
                    .foregroundColor(.stardust)
                    .padding(.horizontal, Space.md)
                
                ForEach(ProgramLibrary.allPrograms) { program in
                    ProgramCard(program: program) {
                        if program.isPremium && !appState.subscriptionTier.isPremium {
                            showPaywall = true
                        } else {
                            selectedProgram = program
                        }
                    }
                    .padding(.horizontal, Space.md)
                }
                
                Spacer(minLength: 120)
            }
        }
        .background(Color.bgDefault)
        .sheet(item: $selectedProgram) { program in
            ProgramDetailView(program: program)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
}

// MARK: - Program Card

struct ProgramCard: View {
    let program: DreamProgram
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Space.md) {
                HStack {
                    Image(systemName: program.icon)
                        .font(.system(size: 24, weight: .light))
                        .foregroundColor(.gold)
                        .frame(width: 44, height: 44)
                        .background(Color.gold.opacity(0.1))
                        .cornerRadius(Radius.sm)
                    
                    Spacer()
                    
                    if program.isPremium {
                        HStack(spacing: 4) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 10))
                            Text("premium")
                                .font(DreamTypography.subtext)
                        }
                        .foregroundColor(.gold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gold.opacity(0.12))
                        .cornerRadius(Radius.sm)
                    }
                }
                
                Text(program.title)
                    .font(.system(size: 20, weight: .regular, design: .serif))
                    .foregroundColor(.textPrimary)
                
                Text(program.subtitle)
                    .font(DreamTypography.body2)
                    .foregroundColor(.stardust)
                    .lineLimit(2)
                
                Text(program.progressLabel)
                    .font(DreamTypography.subtext)
                    .foregroundColor(.stardust)
            }
            .padding(Space.md)
            .background(Color.bgElevated)
            .cornerRadius(Radius.md)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md)
                    .stroke(Color.gold.opacity(0.1), lineWidth: 1)
            )
        }
    }
}

// MARK: - Program Detail View

struct ProgramDetailView: View {
    let program: DreamProgram
    @Environment(\.dismiss) var dismiss
    @State private var completedDays: Set<Int> = []
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: Space.lg) {
                    // Header
                    VStack(alignment: .leading, spacing: Space.sm) {
                        Text(program.title)
                            .font(.system(size: 28, weight: .regular, design: .serif))
                            .foregroundColor(.textPrimary)
                        
                        Text(program.subtitle)
                            .font(DreamTypography.body1)
                            .foregroundColor(.stardust)
                        
                        // Progress bar
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.twilight)
                                    .frame(height: 6)
                                
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.gold)
                                    .frame(width: geo.size.width * progress, height: 6)
                            }
                        }
                        .frame(height: 6)
                        
                        Text("\(completedDays.count) of \(program.lengthDays) days complete")
                            .font(DreamTypography.subtext)
                            .foregroundColor(.stardust)
                    }
                    
                    // Steps
                    ForEach(program.steps) { step in
                        StepRow(step: step, isComplete: completedDays.contains(step.dayIndex)) {
                            if completedDays.contains(step.dayIndex) {
                                completedDays.remove(step.dayIndex)
                            } else {
                                completedDays.insert(step.dayIndex)
                            }
                        }
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(Space.md)
            }
            .background(Color.bgDefault)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").foregroundColor(.stardust)
                    }
                }
            }
        }
    }
    
    private var progress: CGFloat {
        CGFloat(completedDays.count) / CGFloat(max(1, program.lengthDays))
    }
}

struct StepRow: View {
    let step: ProgramStep
    let isComplete: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: Space.md) {
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .stroke(isComplete ? Color.gold : Color.stardust.opacity(0.3), lineWidth: 1.5)
                        .frame(width: 28, height: 28)
                    
                    if isComplete {
                        Circle()
                            .fill(Color.gold)
                            .frame(width: 20, height: 20)
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.midnight)
                    } else {
                        Text("\(step.dayIndex)")
                            .font(DreamTypography.subtext)
                            .foregroundColor(.stardust)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("day \(step.dayIndex): \(step.title)")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(isComplete ? .stardust : .textPrimary)
                        .strikethrough(isComplete)
                    
                    Image(systemName: step.activity.icon)
                        .font(.system(size: 12))
                        .foregroundColor(.stardust)
                }
                
                Text(step.description)
                    .font(DreamTypography.body3)
                    .foregroundColor(.stardust)
                    .lineSpacing(2)
                
                Text("\(step.durationMinutes) min")
                    .font(DreamTypography.subtext)
                    .foregroundColor(.textTertiary)
            }
        }
        .padding(.vertical, Space.sm)
    }
}
