import SwiftUI
import AVFoundation

// MARK: - Dream Audio Library
// Adapted from Therma's Sleep & Audio Library pattern.
// Soundscapes and guided sessions designed to enhance dream recall and lucid dreaming.

// MARK: - Models

struct AudioTrack: Identifiable, Codable {
    let id: UUID
    let title: String
    let subtitle: String
    let category: AudioCategory
    let durationSeconds: Int
    let isPremium: Bool
    let fileRef: String         // CDN reference or bundle name
    let artworkName: String     // Asset catalog name
    
    var durationFormatted: String {
        let m = durationSeconds / 60
        return "\(m) min"
    }
}

enum AudioCategory: String, Codable, CaseIterable, Identifiable {
    case dreamPrep    = "dream prep"
    case lucidCues    = "lucid cues"
    case soundscapes  = "soundscapes"
    case breathwork   = "breathwork"
    case stories      = "sleep stories"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .dreamPrep:   return "moon.stars"
        case .lucidCues:   return "sparkles"
        case .soundscapes: return "waveform"
        case .breathwork:  return "wind"
        case .stories:     return "book.closed"
        }
    }
}

// MARK: - Audio Library (seed content)

struct AudioLibrary {
    static let tracks: [AudioTrack] = [
        // Dream Prep
        AudioTrack(id: UUID(), title: "dream intention setting", subtitle: "gentle guide to set your dream focus before sleep", category: .dreamPrep, durationSeconds: 600, isPremium: false, fileRef: "dream_intention_10min", artworkName: "art_intention"),
        AudioTrack(id: UUID(), title: "body scan for dreaming", subtitle: "progressive relaxation to prime dream recall", category: .dreamPrep, durationSeconds: 900, isPremium: false, fileRef: "body_scan_15min", artworkName: "art_bodyscan"),
        AudioTrack(id: UUID(), title: "the hypnagogic bridge", subtitle: "hover at the edge of sleep and waking", category: .dreamPrep, durationSeconds: 1200, isPremium: true, fileRef: "hypnagogic_20min", artworkName: "art_hypnagogic"),
        
        // Lucid Cues
        AudioTrack(id: UUID(), title: "reality check training", subtitle: "build the habit of questioning your state", category: .lucidCues, durationSeconds: 480, isPremium: true, fileRef: "reality_check_8min", artworkName: "art_reality"),
        AudioTrack(id: UUID(), title: "MILD technique guide", subtitle: "mnemonic induction of lucid dreams", category: .lucidCues, durationSeconds: 720, isPremium: true, fileRef: "mild_12min", artworkName: "art_mild"),
        
        // Soundscapes
        AudioTrack(id: UUID(), title: "midnight rain", subtitle: "gentle rain on a quiet rooftop", category: .soundscapes, durationSeconds: 3600, isPremium: false, fileRef: "midnight_rain_60min", artworkName: "art_rain"),
        AudioTrack(id: UUID(), title: "deep ocean drift", subtitle: "underwater ambience with whale song", category: .soundscapes, durationSeconds: 3600, isPremium: false, fileRef: "ocean_drift_60min", artworkName: "art_ocean"),
        AudioTrack(id: UUID(), title: "aurora night", subtitle: "arctic winds and cosmic hum", category: .soundscapes, durationSeconds: 3600, isPremium: true, fileRef: "aurora_60min", artworkName: "art_aurora"),
        
        // Breathwork
        AudioTrack(id: UUID(), title: "4-7-8 sleep breath", subtitle: "the classic pattern for falling asleep", category: .breathwork, durationSeconds: 300, isPremium: false, fileRef: "478_breath_5min", artworkName: "art_breath"),
        AudioTrack(id: UUID(), title: "coherence breathing", subtitle: "balanced inhale and exhale for calm", category: .breathwork, durationSeconds: 600, isPremium: false, fileRef: "coherence_10min", artworkName: "art_coherence"),
        
        // Sleep Stories
        AudioTrack(id: UUID(), title: "the library at the edge of sleep", subtitle: "a wandering story through infinite shelves", category: .stories, durationSeconds: 1800, isPremium: true, fileRef: "library_30min", artworkName: "art_library"),
        AudioTrack(id: UUID(), title: "following the river", subtitle: "a quiet journey downstream to morning", category: .stories, durationSeconds: 1500, isPremium: true, fileRef: "river_25min", artworkName: "art_river"),
    ]
    
    static func tracks(for category: AudioCategory) -> [AudioTrack] {
        tracks.filter { $0.category == category }
    }
}

// MARK: - Audio Player View

struct AudioLibraryView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedCategory: AudioCategory = .dreamPrep
    @State private var playingTrack: AudioTrack? = nil
    @State private var showPaywall = false
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: Space.lg) {
                // Header
                Text("sounds for dreaming")
                    .font(.system(size: 28, weight: .regular, design: .serif))
                    .foregroundColor(.textPrimary)
                    .padding(.horizontal, Space.md)
                    .padding(.top, Space.md)
                
                Text("prepare your mind for deeper, more vivid dreams")
                    .font(DreamTypography.body2)
                    .foregroundColor(.stardust)
                    .padding(.horizontal, Space.md)
                
                // Category tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Space.sm) {
                        ForEach(AudioCategory.allCases) { cat in
                            Button {
                                withAnimation(.easeOut(duration: 0.2)) {
                                    selectedCategory = cat
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: cat.icon)
                                        .font(.system(size: 14))
                                    Text(cat.rawValue)
                                        .font(DreamTypography.buttonSmall)
                                }
                                .foregroundColor(selectedCategory == cat ? .gold : .stardust)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    selectedCategory == cat
                                    ? Color.gold.opacity(0.12)
                                    : Color.twilight.opacity(0.4)
                                )
                                .cornerRadius(Radius.xl)
                            }
                        }
                    }
                    .padding(.horizontal, Space.md)
                }
                
                // Track list
                VStack(spacing: Space.sm) {
                    ForEach(AudioLibrary.tracks(for: selectedCategory)) { track in
                        AudioTrackCard(
                            track: track,
                            isPlaying: playingTrack?.id == track.id,
                            onPlay: {
                                if track.isPremium && !appState.subscriptionTier.isPremium {
                                    showPaywall = true
                                } else {
                                    playingTrack = track
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal, Space.md)
                
                Spacer(minLength: 120)
            }
        }
        .background(Color.bgDefault)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
}

// MARK: - Audio Track Card

struct AudioTrackCard: View {
    let track: AudioTrack
    let isPlaying: Bool
    let onPlay: () -> Void
    
    var body: some View {
        Button(action: onPlay) {
            HStack(spacing: Space.md) {
                // Play button
                ZStack {
                    Circle()
                        .fill(isPlaying ? Color.gold : Color.twilight)
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 16))
                        .foregroundColor(isPlaying ? .midnight : .gold)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(track.title)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.textPrimary)
                        
                        if track.isPremium {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.gold)
                        }
                    }
                    
                    Text(track.subtitle)
                        .font(DreamTypography.body3)
                        .foregroundColor(.stardust)
                        .lineLimit(1)
                }
                
                Spacer()
                
                Text(track.durationFormatted)
                    .font(DreamTypography.subtext)
                    .foregroundColor(.stardust)
            }
            .padding(Space.md)
            .background(Color.bgElevated)
            .cornerRadius(Radius.md)
        }
    }
}
