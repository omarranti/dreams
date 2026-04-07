import SwiftUI
import Combine

class CompanionViewModel: ObservableObject {
    @Published var messages: [CompanionMessage] = []
    @Published var isTyping = false
    @Published var conversationsThisWeek = 0
    
    // Three-Tier Permission Model
    enum CompanionTier {
        case witness   // Listen, reflect back, ask follow-up
        case notice    // Point out patterns (after 5+ dreams)
        case suggest   // Offer gentle prompts (user-initiated)
    }
    
    var currentTier: CompanionTier = .witness
    
    // MARK: - Send Message
    
    func sendMessage(_ text: String, dreamStore: DreamStore) {
        let userMessage = CompanionMessage(role: .user, content: text)
        messages.append(userMessage)
        
        // Determine tier based on dream count
        if dreamStore.dreams.count >= 5 {
            currentTier = .notice
        }
        
        // Simulate companion response
        isTyping = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self = self else { return }
            let response = self.generateResponse(to: text, dreamStore: dreamStore)
            self.messages.append(response)
            self.isTyping = false
        }
    }
    
    // MARK: - Response Generation
    // In production, this calls Vertex AI / Gemini via backend API.
    // For now, uses template-based responses following the response framework:
    // 1. Acknowledge (1 sentence)
    // 2. Observe (0-1 sentence, if pattern exists)
    // 3. Invite (1 sentence, open-ended question)
    
    private func generateResponse(to input: String, dreamStore: DreamStore) -> CompanionMessage {
        let lowered = input.lowercased()
        
        // Check for distress signals
        if lowered.contains("hurt") || lowered.contains("harm") || lowered.contains("suicide") || lowered.contains("die") {
            return CompanionMessage(
                role: .companion,
                content: "that sounds really heavy. if you're in crisis, please reach out to the 988 Suicide & Crisis Lifeline by calling or texting 988. you deserve support from someone who can truly help."
            )
        }
        
        // Check for "what does my dream mean?" pattern
        if lowered.contains("what does") && lowered.contains("mean") {
            return CompanionMessage(
                role: .companion,
                content: "there are some common threads people notice with dreams like that, but you're the expert on your own inner world. what stood out to you most when you woke up?"
            )
        }
        
        // Pattern observation (Notice tier)
        if currentTier == .notice || currentTier == .suggest {
            let recentThemes = dreamStore.dreams.prefix(7).flatMap { $0.tags }
            let themeCounts = Dictionary(recentThemes.map { ($0, 1) }, uniquingKeysWith: +)
            if let topTheme = themeCounts.max(by: { $0.value < $1.value }), topTheme.value >= 3 {
                return CompanionMessage(
                    role: .companion,
                    content: "thank you for sharing that. \(topTheme.key) has shown up in \(topTheme.value) of your recent dreams. what does that theme feel like when you sit with it?",
                    actionCard: ActionCard(type: .tagTheme, preview: topTheme.key)
                )
            }
        }
        
        // Default: Acknowledge + Invite (Witness tier)
        let responses = [
            "that's worth sitting with for a moment. what part of the dream felt most vivid when you first woke up?",
            "thank you for sharing that. sometimes just naming what happened is enough. is there a feeling that's lingering from it?",
            "that's interesting. dreams like that often carry something worth noticing. what was the strongest emotion you remember?",
            "you're paying attention, and that matters. was there anything in that dream that surprised you?",
            "there's something there. is there a part of the dream you keep coming back to?",
        ]
        
        let index = abs(input.hashValue) % responses.count
        
        // Potentially attach a save action card
        var actionCard: ActionCard? = nil
        if lowered.contains("dream") || lowered.contains("last night") || lowered.contains("i dreamed") {
            actionCard = ActionCard(type: .saveDream, preview: String(input.prefix(50)))
        }
        
        return CompanionMessage(
            role: .companion,
            content: responses[index],
            actionCard: actionCard
        )
    }
    
    // MARK: - Free Tier Check
    
    func canChat(tier: SubscriptionTier) -> Bool {
        guard !tier.isPremium else { return true }
        return conversationsThisWeek < 3
    }
    
    // MARK: - Action Card Handling
    
    func confirmAction(for messageId: UUID) {
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            messages[index].actionCard?.state = .confirmed
            // Append confirmation microcopy
            if let copy = messages[index].actionCard?.type.confirmedCopy {
                let confirmation = CompanionMessage(role: .companion, content: copy)
                messages.append(confirmation)
            }
        }
    }
    
    func declineAction(for messageId: UUID) {
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            messages[index].actionCard?.state = .declined
            // Append declined microcopy
            if let copy = messages[index].actionCard?.type.declinedCopy {
                let declined = CompanionMessage(role: .companion, content: copy)
                messages.append(declined)
            }
        }
    }
}
