import SwiftUI
import Foundation

// MARK: - Dream Entry

struct DreamEntry: Identifiable, Codable {
    let id: UUID
    var title: String           // First line or auto-generated
    var content: String         // Full dream text (encrypted at rest)
    var emotion: DreamEmotion
    var tags: [String]
    var isFragment: Bool        // "Just a Fragment" option
    var isStarred: Bool
    var createdAt: Date
    var dreamedAt: Date         // When the dream occurred (auto-detected, editable)
    
    init(
        id: UUID = UUID(),
        title: String = "",
        content: String,
        emotion: DreamEmotion = .neutral,
        tags: [String] = [],
        isFragment: Bool = false,
        isStarred: Bool = false,
        createdAt: Date = Date(),
        dreamedAt: Date = Date()
    ) {
        self.id = id
        self.title = title.isEmpty ? String(content.prefix(60)) : title
        self.content = content
        self.emotion = emotion
        self.tags = tags
        self.isFragment = isFragment
        self.isStarred = isStarred
        self.createdAt = createdAt
        self.dreamedAt = dreamedAt
    }
    
    // Truncated preview for cards
    var preview: String {
        let truncated = content.prefix(60)
        return truncated.count < content.count ? "\(truncated)..." : String(truncated)
    }
    
    // Dominant theme for calendar coloring
    var dominantTheme: DreamTheme {
        if tags.contains(where: { $0.lowercased().contains("water") || $0.lowercased().contains("ocean") || $0.lowercased().contains("rain") }) { return .water }
        if tags.contains(where: { $0.lowercased().contains("nature") || $0.lowercased().contains("forest") || $0.lowercased().contains("animal") }) { return .nature }
        if tags.contains(where: { $0.lowercased().contains("fire") || $0.lowercased().contains("warm") || $0.lowercased().contains("light") }) { return .fire }
        if tags.contains(where: { $0.lowercased().contains("surreal") || $0.lowercased().contains("flying") || $0.lowercased().contains("abstract") }) { return .surreal }
        return .neutral
    }
}

// MARK: - Emotions

enum DreamEmotion: String, CaseIterable, Codable, Identifiable {
    case peaceful   = "peaceful"
    case anxious    = "anxious"
    case confused   = "confused"
    case excited    = "excited"
    case fearful    = "fearful"
    case nostalgic  = "nostalgic"
    case surreal    = "surreal"
    case joyful     = "joyful"
    case melancholy = "melancholy"
    case neutral    = "neutral"
    
    var id: String { rawValue }
    
    var emoji: String {
        switch self {
        case .peaceful:   return "\u{1F30A}"  // 🌊
        case .anxious:    return "\u{1F32A}"  // 🌪
        case .confused:   return "\u{1F300}"  // 🌀
        case .excited:    return "\u{2728}"   // ✨
        case .fearful:    return "\u{1F319}"  // 🌙
        case .nostalgic:  return "\u{1F305}"  // 🌅
        case .surreal:    return "\u{1F30C}"  // 🌌
        case .joyful:     return "\u{2600}"   // ☀️
        case .melancholy: return "\u{1F327}"  // 🌧
        case .neutral:    return "\u{2601}"   // ☁️
        }
    }
    
    var label: String { rawValue }
}

// MARK: - Dream Themes (for calendar coloring)

enum DreamTheme: String, Codable {
    case water   = "water"
    case nature  = "nature"
    case fire    = "fire"
    case surreal = "surreal"
    case neutral = "neutral"
    
    var color: Color {
        switch self {
        case .water:   return .themeWater
        case .nature:  return .themeNature
        case .fire:    return .themeFire
        case .surreal: return .themeSurreal
        case .neutral: return .themeNeutral
        }
    }
}

// MARK: - Companion Message

struct CompanionMessage: Identifiable, Codable {
    let id: UUID
    let role: MessageRole
    let content: String
    let timestamp: Date
    var actionCard: ActionCard?
    
    init(id: UUID = UUID(), role: MessageRole, content: String, timestamp: Date = Date(), actionCard: ActionCard? = nil) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
        self.actionCard = actionCard
    }
}

enum MessageRole: String, Codable {
    case user
    case companion
}

// MARK: - Action Cards (surface inline during companion chat)

struct ActionCard: Identifiable, Codable {
    let id: UUID
    let type: ActionType
    let preview: String
    var state: ActionState
    
    init(id: UUID = UUID(), type: ActionType, preview: String, state: ActionState = .pending) {
        self.id = id
        self.type = type
        self.preview = preview
        self.state = state
    }
}

enum ActionType: String, Codable {
    case saveDream       = "save_dream"
    case sleepIntention  = "sleep_intention"
    case saveReflection  = "save_reflection"
    case setReminder     = "set_reminder"
    case tagTheme        = "tag_theme"
    
    var icon: String {
        switch self {
        case .saveDream:      return "book.closed"
        case .sleepIntention: return "moon.stars"
        case .saveReflection: return "text.bubble"
        case .setReminder:    return "bell"
        case .tagTheme:       return "tag"
        }
    }
    
    var title: String {
        switch self {
        case .saveDream:      return "save to dream journal"
        case .sleepIntention: return "create sleep intention"
        case .saveReflection: return "save reflection"
        case .setReminder:    return "set reminder"
        case .tagTheme:       return "tag this theme"
        }
    }
    
    // Post-action confirmed copy
    var confirmedCopy: String {
        switch self {
        case .saveDream:      return "that's in your journal now. you can come back to it whenever you want."
        case .sleepIntention: return "done. this'll be here when tomorrow starts."
        case .saveReflection: return "saved. you can revisit this whenever it feels useful."
        case .setReminder:    return "set. you'll get a gentle nudge."
        case .tagTheme:       return "noted. patterns become clearer when you name them."
        }
    }
    
    // Post-action declined copy
    var declinedCopy: String {
        switch self {
        case .saveDream:      return "that's okay, remembering it was the important part."
        case .sleepIntention: return "you know what feels right for you."
        case .saveReflection: return "the reflecting itself was the work."
        case .setReminder:    return "you'll know when the time is right."
        case .tagTheme:       return "no need. you're already paying attention."
        }
    }
}

enum ActionState: String, Codable {
    case pending
    case confirmed
    case declined
}

// MARK: - Reflection

struct Reflection: Identifiable, Codable {
    let id: UUID
    var content: String
    var prompt: String
    var createdAt: Date
    
    init(id: UUID = UUID(), content: String, prompt: String = "what's on your mind as the day ends?", createdAt: Date = Date()) {
        self.id = id
        self.content = content
        self.prompt = prompt
        self.createdAt = createdAt
    }
}

// MARK: - Sleep Intention

struct SleepIntention: Identifiable, Codable {
    let id: UUID
    var content: String
    var targetDate: Date
    var isCompleted: Bool
    
    init(id: UUID = UUID(), content: String, targetDate: Date = Date(), isCompleted: Bool = false) {
        self.id = id
        self.content = content
        self.targetDate = targetDate
        self.isCompleted = isCompleted
    }
}

// MARK: - Streak

struct DreamStreak: Codable {
    var currentCount: Int = 0
    var longestCount: Int = 0
    var lastLoggedAt: Date?
    
    mutating func recordEntry() {
        let calendar = Calendar.current
        if let last = lastLoggedAt, calendar.isDateInYesterday(last) {
            currentCount += 1
        } else if let last = lastLoggedAt, calendar.isDateInToday(last) {
            // Same day, no increment
        } else {
            currentCount = 1
        }
        longestCount = max(longestCount, currentCount)
        lastLoggedAt = Date()
    }
}

// MARK: - Daily Quote

struct DailyQuote {
    let text: String
    let attribution: String?
    
    static let quotes: [DailyQuote] = [
        DailyQuote(text: "the dream is the small hidden door in the deepest and most intimate sanctum of the soul", attribution: nil),
        DailyQuote(text: "dreams are the touchstones of our characters", attribution: nil),
        DailyQuote(text: "all that we see or seem is but a dream within a dream", attribution: nil),
        DailyQuote(text: "in dreams we enter a world that's entirely our own", attribution: nil),
        DailyQuote(text: "your vision will become clear only when you can look into your own heart", attribution: nil),
        DailyQuote(text: "the best way to make your dreams come true is to wake up", attribution: nil),
        DailyQuote(text: "dreams are illustrations from the book your soul is writing about you", attribution: nil),
    ]
    
    static var today: DailyQuote {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return quotes[dayOfYear % quotes.count]
    }
}
