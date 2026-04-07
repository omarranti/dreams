import SwiftUI
import Combine

class DreamStore: ObservableObject {
    @Published var dreams: [DreamEntry] = []
    @Published var reflections: [Reflection] = []
    @Published var intentions: [SleepIntention] = []
    @Published var streak: DreamStreak = DreamStreak()
    @Published var recentTags: [String] = ["recurring", "vivid", "water", "flying", "falling"]
    
    private let dreamsKey = "saved_dreams"
    private let streakKey = "dream_streak"
    
    init() {
        loadDreams()
        loadStreak()
    }
    
    // MARK: - Dream Operations
    
    func saveDream(_ dream: DreamEntry) {
        dreams.insert(dream, at: 0)
        streak.recordEntry()
        
        // Update recent tags
        for tag in dream.tags {
            if !recentTags.contains(tag) {
                recentTags.insert(tag, at: 0)
                if recentTags.count > 10 { recentTags.removeLast() }
            }
        }
        
        persistDreams()
        persistStreak()
    }
    
    func toggleStar(for dreamId: UUID) {
        if let index = dreams.firstIndex(where: { $0.id == dreamId }) {
            dreams[index].isStarred.toggle()
            persistDreams()
        }
    }
    
    func deleteDream(_ dreamId: UUID) {
        dreams.removeAll { $0.id == dreamId }
        persistDreams()
    }
    
    // MARK: - Queries
    
    var dreamsThisMonth: Int {
        let calendar = Calendar.current
        let now = Date()
        return dreams.filter { calendar.isDate($0.createdAt, equalTo: now, toGranularity: .month) }.count
    }
    
    var dreamsThisWeek: Int {
        let calendar = Calendar.current
        let now = Date()
        return dreams.filter { calendar.isDate($0.createdAt, equalTo: now, toGranularity: .weekOfYear) }.count
    }
    
    var lastDreamDate: Date? {
        dreams.first?.createdAt
    }
    
    var lastDreamTimeAgo: String {
        guard let date = lastDreamDate else { return "no dreams yet" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return "last dream was \(formatter.localizedString(for: date, relativeTo: Date()))"
    }
    
    func dreams(for date: Date) -> [DreamEntry] {
        let calendar = Calendar.current
        return dreams.filter { calendar.isDate($0.dreamedAt, inSameDayAs: date) }
    }
    
    func dominantTheme(for date: Date) -> DreamTheme? {
        let dayDreams = dreams(for: date)
        guard !dayDreams.isEmpty else { return nil }
        return dayDreams.first?.dominantTheme
    }
    
    func filteredDreams(tag: String?) -> [DreamEntry] {
        guard let tag = tag else { return dreams }
        return dreams.filter { $0.tags.contains(tag) }
    }
    
    // MARK: - Free Tier Limits
    
    func canLogDream(tier: SubscriptionTier) -> Bool {
        guard !tier.isPremium else { return true }
        return dreamsThisWeek < 3
    }
    
    func dreamsRemainingThisWeek(tier: SubscriptionTier) -> Int {
        guard !tier.isPremium else { return Int.max }
        return max(0, 3 - dreamsThisWeek)
    }
    
    // MARK: - Reflections
    
    func saveReflection(_ reflection: Reflection) {
        reflections.insert(reflection, at: 0)
    }
    
    // MARK: - Intentions
    
    func saveIntention(_ intention: SleepIntention) {
        intentions.insert(intention, at: 0)
    }
    
    // MARK: - Persistence (UserDefaults for MVP, migrate to SwiftData later)
    
    private func persistDreams() {
        if let encoded = try? JSONEncoder().encode(dreams) {
            UserDefaults.standard.set(encoded, forKey: dreamsKey)
        }
    }
    
    private func loadDreams() {
        if let data = UserDefaults.standard.data(forKey: dreamsKey),
           let decoded = try? JSONDecoder().decode([DreamEntry].self, from: data) {
            dreams = decoded
        }
    }
    
    private func persistStreak() {
        if let encoded = try? JSONEncoder().encode(streak) {
            UserDefaults.standard.set(encoded, forKey: streakKey)
        }
    }
    
    private func loadStreak() {
        if let data = UserDefaults.standard.data(forKey: streakKey),
           let decoded = try? JSONDecoder().decode(DreamStreak.self, from: data) {
            streak = decoded
        }
    }
}
