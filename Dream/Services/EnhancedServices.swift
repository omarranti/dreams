import SwiftUI
import Foundation

// ═══════════════════════════════════════════════════════════════
// WEEKLY DREAM RECAP
// Adapted from Therma's Weekly Report pattern.
// Surfaces a weekly summary of dreams, patterns, sleep quality.
// ═══════════════════════════════════════════════════════════════

struct WeeklyRecap: Identifiable {
    let id = UUID()
    let weekStarting: Date
    let totalDreams: Int
    let streak: Int
    let dominantEmotion: DreamEmotion
    let topThemes: [String]
    let avgSleepQuality: SleepQuality?
    let insight: String    // AI-generated or template-based
}

class WeeklyRecapService {
    
    static func generateRecap(from store: DreamStore, sleep: HealthKitService?) -> WeeklyRecap {
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now)!
        
        let weekDreams = store.dreams.filter { $0.createdAt >= weekAgo }
        
        // Dominant emotion
        let emotionCounts = Dictionary(weekDreams.map { ($0.emotion, 1) }, uniquingKeysWith: +)
        let dominantEmotion = emotionCounts.max(by: { $0.value < $1.value })?.key ?? .neutral
        
        // Top themes (from tags)
        let allTags = weekDreams.flatMap { $0.tags }
        let tagCounts = Dictionary(allTags.map { ($0, 1) }, uniquingKeysWith: +)
        let topThemes = tagCounts.sorted(by: { $0.value > $1.value }).prefix(3).map(\.key)
        
        // Generate insight
        let insight = generateInsight(dreamCount: weekDreams.count, emotion: dominantEmotion, themes: topThemes)
        
        return WeeklyRecap(
            weekStarting: weekAgo,
            totalDreams: weekDreams.count,
            streak: store.streak.currentCount,
            dominantEmotion: dominantEmotion,
            topThemes: topThemes,
            avgSleepQuality: sleep?.lastNightSleep?.quality,
            insight: insight
        )
    }
    
    private static func generateInsight(dreamCount: Int, emotion: DreamEmotion, themes: [String]) -> String {
        if dreamCount == 0 {
            return "no dreams captured this week. that's okay. the practice is always here when you're ready."
        }
        if dreamCount >= 5 {
            return "you've been paying attention. \(dreamCount) dreams this week. \(emotion.label) was the dominant feeling. patterns take shape when you show up consistently."
        }
        if !themes.isEmpty {
            return "\(themes.joined(separator: ", ")) showed up this week. noticing what repeats is the first step toward understanding."
        }
        return "\(dreamCount) dreams this week. every one is a data point in a larger picture that's still forming."
    }
}

// MARK: - Weekly Recap View

struct WeeklyRecapView: View {
    let recap: WeeklyRecap
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: Space.lg) {
                // Header
                VStack(spacing: Space.sm) {
                    Text("\u{263E}")
                        .font(.system(size: 36))
                        .foregroundColor(.gold)
                    
                    Text("your week in dreams")
                        .font(.system(size: 24, weight: .regular, design: .serif))
                        .foregroundColor(.textPrimary)
                    
                    Text(weekLabel)
                        .font(DreamTypography.subtext)
                        .foregroundColor(.stardust)
                }
                .padding(.top, Space.xl)
                
                // Stats grid
                HStack(spacing: Space.md) {
                    statCard(value: "\(recap.totalDreams)", label: "dreams")
                    statCard(value: "\(recap.streak)", label: "streak")
                    statCard(value: recap.dominantEmotion.emoji, label: recap.dominantEmotion.label)
                }
                .padding(.horizontal, Space.md)
                
                // Top themes
                if !recap.topThemes.isEmpty {
                    VStack(alignment: .leading, spacing: Space.sm) {
                        Text("RECURRING THEMES")
                            .font(DreamTypography.overline)
                            .foregroundColor(.stardust)
                            .tracking(1.2)
                        
                        HStack(spacing: Space.sm) {
                            ForEach(recap.topThemes, id: \.self) { theme in
                                Text("#\(theme)")
                                    .font(DreamTypography.buttonSmall)
                                    .foregroundColor(.nebula)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.nebula.opacity(0.12))
                                    .cornerRadius(Radius.sm)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Space.md)
                }
                
                // Insight
                VStack(alignment: .leading, spacing: Space.sm) {
                    Text(recap.insight)
                        .font(.system(size: 15, weight: .regular, design: .serif))
                        .foregroundColor(.textPrimary)
                        .lineSpacing(4)
                        .italic()
                }
                .padding(Space.md)
                .background(Color.gold.opacity(0.05))
                .cornerRadius(Radius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.md)
                        .stroke(Color.gold.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, Space.md)
                
                // Close
                Button {
                    dismiss()
                } label: {
                    Text("close")
                        .font(DreamTypography.buttonLarge)
                        .foregroundColor(.stardust)
                }
                .padding(.top, Space.md)
                
                Spacer(minLength: 40)
            }
        }
        .background(Color.bgDefault)
    }
    
    private func statCard(value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 28, weight: .regular, design: .serif))
                .foregroundColor(.gold)
            Text(label)
                .font(DreamTypography.subtext)
                .foregroundColor(.stardust)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Space.md)
        .background(Color.bgElevated)
        .cornerRadius(Radius.md)
    }
    
    private var weekLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: recap.weekStarting)) \u{2013} \(formatter.string(from: Date()))"
    }
}

// ═══════════════════════════════════════════════════════════════
// COMPANION MEMORY SERVICE
// Adapted from Therma's long-term memory architecture.
// Stores key facts and themes from conversations using
// embeddings for semantic retrieval (vector DB in production).
// ═══════════════════════════════════════════════════════════════

class CompanionMemory: ObservableObject {
    @Published var memories: [MemoryEntry] = []
    
    struct MemoryEntry: Identifiable, Codable {
        let id: UUID
        let content: String          // The remembered fact or theme
        let source: MemorySource     // Where it came from
        let importance: Float        // 0-1 relevance score
        let createdAt: Date
        let tags: [String]
    }
    
    enum MemorySource: String, Codable {
        case dream          // Extracted from dream entry
        case conversation   // From companion chat
        case reflection     // From daily reflection
        case pattern        // Detected cross-dream pattern
    }
    
    // MARK: - Add Memory
    
    func remember(_ content: String, source: MemorySource, importance: Float = 0.5, tags: [String] = []) {
        let entry = MemoryEntry(
            id: UUID(),
            content: content,
            source: source,
            importance: importance,
            createdAt: Date(),
            tags: tags
        )
        memories.append(entry)
        persist()
    }
    
    // MARK: - Recall (semantic search stub)
    // In production: use vector DB (Pinecone/Weaviate) with cosine similarity
    // For MVP: keyword matching against stored memories
    
    func recall(query: String, limit: Int = 5) -> [MemoryEntry] {
        let queryWords = Set(query.lowercased().split(separator: " ").map(String.init))
        
        return memories
            .map { entry in
                let entryWords = Set(entry.content.lowercased().split(separator: " ").map(String.init))
                let overlap = Float(queryWords.intersection(entryWords).count) / Float(max(1, queryWords.count))
                return (entry, overlap + entry.importance * 0.3)
            }
            .sorted { $0.1 > $1.1 }
            .prefix(limit)
            .map(\.0)
    }
    
    // MARK: - Build Context for Companion
    // Creates a summary of relevant memories to prepend to AI prompt
    
    func contextSummary(for query: String) -> String {
        let relevant = recall(query: query, limit: 3)
        guard !relevant.isEmpty else { return "" }
        
        let lines = relevant.map { "- \($0.content)" }
        return "the user has previously shared:\n" + lines.joined(separator: "\n")
    }
    
    // MARK: - Auto-Extract from Dreams
    
    func extractFromDream(_ dream: DreamEntry) {
        // Remember emotional patterns
        remember(
            "dreamed about \(dream.tags.joined(separator: ", ")) with a \(dream.emotion.label) feeling",
            source: .dream,
            importance: 0.5,
            tags: dream.tags
        )
        
        // Flag starred dreams as high importance
        if dream.isStarred {
            remember(
                "starred dream: \(dream.preview)",
                source: .dream,
                importance: 0.8,
                tags: dream.tags
            )
        }
    }
    
    // MARK: - Persistence
    
    private func persist() {
        if let data = try? JSONEncoder().encode(memories) {
            UserDefaults.standard.set(data, forKey: "companion_memories")
        }
    }
    
    func load() {
        if let data = UserDefaults.standard.data(forKey: "companion_memories"),
           let decoded = try? JSONDecoder().decode([MemoryEntry].self, from: data) {
            memories = decoded
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// DAILY MICRO-CONTENT
// Adapted from Therma's daily affirmation + widget pattern.
// Dream prompts and reflections surfaced daily.
// ═══════════════════════════════════════════════════════════════

struct DailyDreamPrompt {
    let text: String
    let category: PromptCategory
    
    enum PromptCategory: String {
        case recall     = "recall"
        case reflection = "reflection"
        case curiosity  = "curiosity"
        case intention  = "intention"
    }
    
    static let prompts: [DailyDreamPrompt] = [
        DailyDreamPrompt(text: "what's the last dream you remember clearly?", category: .recall),
        DailyDreamPrompt(text: "if your dreams were a movie, what genre would they be this week?", category: .reflection),
        DailyDreamPrompt(text: "is there a place that keeps appearing in your dreams?", category: .curiosity),
        DailyDreamPrompt(text: "tonight, try to notice your hands in your dream.", category: .intention),
        DailyDreamPrompt(text: "what emotion did you wake up with this morning?", category: .recall),
        DailyDreamPrompt(text: "if you could ask your dream self one question, what would it be?", category: .curiosity),
        DailyDreamPrompt(text: "set an intention: tonight i will remember my dreams.", category: .intention),
        DailyDreamPrompt(text: "describe the light in your last dream. was it day or night?", category: .recall),
        DailyDreamPrompt(text: "what's a dream you had as a child that you still remember?", category: .reflection),
        DailyDreamPrompt(text: "before sleep tonight, picture a door. decide to open it.", category: .intention),
        DailyDreamPrompt(text: "who showed up in your dreams this week?", category: .recall),
        DailyDreamPrompt(text: "is there a feeling in your dreams that doesn't match waking life?", category: .curiosity),
        DailyDreamPrompt(text: "notice: what color keeps appearing in your dreams?", category: .reflection),
        DailyDreamPrompt(text: "tonight, try to read something in your dream.", category: .intention),
    ]
    
    static var today: DailyDreamPrompt {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return prompts[dayOfYear % prompts.count]
    }
}

// ═══════════════════════════════════════════════════════════════
// EXPERIMENTATION FRAMEWORK
// Adapted from Therma's A/B testing + feature flags architecture.
// Server-driven experiments for paywall, onboarding, copy variants.
// ═══════════════════════════════════════════════════════════════

class ExperimentService: ObservableObject {
    @Published var assignments: [String: String] = [:]  // experimentKey: variant
    
    // MARK: - Experiment Keys
    struct Keys {
        static let paywallLayout   = "paywall_layout_v1"     // annual_first vs balanced
        static let onboardingCopy  = "onboarding_copy_v1"    // default vs alt
        static let ctaColor        = "cta_color_v1"          // midnight vs gold
        static let trialLength     = "trial_length_v1"       // 7day vs 14day
    }
    
    // MARK: - Get Variant
    
    func variant(for key: String) -> String {
        assignments[key] ?? "control"
    }
    
    // MARK: - Local Assignment (swap for server-driven in production)
    
    func assignExperiments() {
        // In production: GET /experiments/assign?keys=paywall_v1,onboarding_copy_v1
        // For MVP: local random assignment with persistence
        
        let keys = [Keys.paywallLayout, Keys.onboardingCopy, Keys.ctaColor, Keys.trialLength]
        
        for key in keys {
            if assignments[key] == nil {
                // 50/50 split
                assignments[key] = Bool.random() ? "control" : "variant"
            }
        }
        
        persist()
    }
    
    // MARK: - Track Exposure
    
    func trackExposure(key: String) {
        // In production: POST analytics event
        // experiment_assigned(key, variant, timestamp)
        print("[Experiment] Exposed: \(key) = \(variant(for: key))")
    }
    
    // MARK: - Track Conversion
    
    func trackConversion(key: String, event: String) {
        print("[Experiment] Conversion: \(key) = \(variant(for: key)), event = \(event)")
    }
    
    // MARK: - Persistence
    
    private func persist() {
        UserDefaults.standard.set(assignments, forKey: "experiment_assignments")
    }
    
    func load() {
        if let saved = UserDefaults.standard.dictionary(forKey: "experiment_assignments") as? [String: String] {
            assignments = saved
        }
    }
}
