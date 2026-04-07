# dream — iOS App

> see it to free it.

A personal dream journaling and interpretation app powered by a conversational companion. Built with SwiftUI for iOS 17+.

---

## Project Structure

```
Dream/
├── App/
│   ├── DreamApp.swift              # Entry point (@main)
│   └── AppState.swift              # Global app state (onboarding, subscription, user prefs)
│
├── DesignSystem/
│   └── DesignTokens.swift          # Colors, typography, spacing, radii, shadows, gradients
│
├── Models/
│   └── Models.swift                # DreamEntry, Emotions, Themes, CompanionMessage,
│                                   # ActionCard, Reflection, SleepIntention, Streak, DailyQuote
│
├── ViewModels/
│   ├── DreamStore.swift            # Dream persistence, queries, free tier limits, streak tracking
│   └── CompanionViewModel.swift    # AI companion logic, 3-tier permission model, guardrails
│
├── Views/
│   ├── MainTabView.swift           # Custom tab bar (Home, Companion center-elevated, Journal)
│   ├── Home/
│   │   └── HomeView.swift          # Dream ring, daily quote, reflection card, companion entry
│   ├── Journal/
│   │   └── JournalView.swift       # Calendar heatmap, filter chips, dream card list, stats
│   ├── Companion/
│   │   └── CompanionChatView.swift # Full chat UI, typing indicator, action cards, consent modal
│   ├── DreamEntry/
│   │   └── DreamEntryView.swift    # Dream capture (text + voice), emotion picker, tags, save
│   ├── Onboarding/
│   │   └── OnboardingView.swift    # 4-screen onboarding with progress dots
│   ├── Paywall/
│   │   └── PaywallView.swift       # 4 pricing tiers, App Store compliant disclosures
│   └── Settings/
│       └── SettingsView.swift      # Profile, preferences, data/privacy, plus DreamCard component
│
└── Info.plist                      # App configuration, microphone permission, dark mode default
```

---

## Setup Instructions

### 1. Create Xcode Project
1. Open Xcode 15+ (requires Swift 5.9+ / iOS 17 SDK)
2. File → New → Project → iOS → App
3. Product Name: `Dream`
4. Interface: SwiftUI
5. Language: Swift
6. Bundle Identifier: `com.yourname.dream`

### 2. Add Source Files
1. Delete the auto-generated `ContentView.swift`
2. Drag all folders from this package into your Xcode project navigator
3. Make sure "Copy items if needed" is checked
4. Ensure all .swift files are added to the Dream target

### 3. Configure
1. Set deployment target to iOS 17.0
2. Set supported orientations to Portrait only
3. Replace the auto-generated Info.plist with the provided one
4. Set the app icon (create a 1024x1024 icon per the brand spec)

### 4. Build & Run
1. Select an iPhone 15 Pro simulator (or physical device)
2. Build (⌘B) and Run (⌘R)
3. The onboarding flow will appear on first launch

---

## What's Implemented

### Screens
- [x] Onboarding (4 screens, skippable, no paywall)
- [x] Home (dream ring, daily quote, reflection, companion entry)
- [x] Journal (calendar heatmap, filter chips, dream cards, empty state)
- [x] Companion Chat (full chat UI, typing indicator, action cards, consent modal)
- [x] Dream Entry (text input, emotion picker, tags, voice placeholder, fragment option)
- [x] Paywall (4 tiers, App Store compliant, warm gradient design)
- [x] Settings (profile, preferences, data/privacy, about)

### Design System
- [x] Full brand color palette (Midnight, Twilight, Gold, Moonlight, Cloud, Nebula, Stardust)
- [x] Typography tokens (serif headings + sans body)
- [x] 4px spacing grid
- [x] Corner radii + shadow tokens
- [x] Gradient definitions

### Data & Logic
- [x] Dream persistence (UserDefaults for MVP)
- [x] Streak tracking
- [x] Free tier limits (3 dreams/week, 3 conversations/week)
- [x] Emotion and theme classification
- [x] Calendar heatmap with theme coloring
- [x] Post-action microcopy (confirmed + declined states)

### AI Companion
- [x] 3-tier permission model (Witness → Notice → Suggest)
- [x] Response framework (Acknowledge → Observe → Invite)
- [x] Guardrails (distress detection, no definitive interpretations)
- [x] Pattern detection across recent dreams
- [x] Action cards with confirm/decline flows
- [x] Template-based responses (swap for Vertex AI / Gemini in production)

---

## Production Roadmap

### Before App Store Submission
- [ ] Replace UserDefaults with SwiftData / Core Data
- [ ] Implement StoreKit 2 for real subscription handling
- [ ] Connect AI companion to Vertex AI / Gemini backend
- [ ] Add speech-to-text (Apple Speech framework or Whisper)
- [ ] Implement E2E encryption for dream content
- [ ] Add proper error states on all screens
- [ ] App Store screenshots (6 minimum)
- [ ] Privacy Policy + Terms of Service web pages
- [ ] Custom app icon (crescent moon + thought cloud)

### Post-Launch
- [ ] Cloud sync (opt-in)
- [ ] Advanced pattern insights
- [ ] PDF export
- [ ] iOS widget (dream ring)
- [ ] Apple Watch companion
- [ ] Push notification scheduling

---

## Brand Reference

| Token | Hex | Role |
|-------|-----|------|
| Midnight | #0A0E1A | Primary backgrounds |
| Twilight | #1B2240 | Elevated surfaces |
| Gold | #C8A96E | CTAs, accents, premium |
| Moonlight | #E8E0D0 | Light backgrounds |
| Cloud | #F0EFE2 | Input fields |
| Nebula | #6B5B95 | Tags, accents |
| Stardust | #A8A090 | Secondary text |

**Fonts:** Pangaia (headings) → system serif fallback. Inter (body) → system sans fallback.

**Voice:** lowercase-default. casual but not sloppy. thoughtful friend, not therapist.

---

*this is version 1.0. if it's not in the spec, check before building it.*
