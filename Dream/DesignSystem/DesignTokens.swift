import SwiftUI

// MARK: - Brand Colors
// The palette is built around deep nighttime tones grounded by warm gold accents.
// Emotional register: safe, intimate, mysterious without being dark, premium without being cold.

extension Color {
    // Brand Primary
    static let midnight   = Color(hex: "0A0E1A")  // Primary: nav bars, headers, dark mode base
    static let ink        = Color(hex: "050F1A")  // Typography on light backgrounds
    static let twilight   = Color(hex: "1B2240")  // Card backgrounds, elevated surfaces
    static let gold       = Color(hex: "C8A96E")  // CTAs, selected states, premium badges
    static let moonlight  = Color(hex: "E8E0D0")  // Light mode backgrounds, card surfaces
    static let cloud      = Color(hex: "F0EFE2")  // Page backgrounds, input fields
    static let stardust   = Color(hex: "A8A090")  // Secondary text, timestamps, metadata
    static let nebula     = Color(hex: "6B5B95")  // Dream tags, accent illustrations
    
    // Background Tokens
    static let bgDefault    = Color(hex: "0A0E1A")
    static let bgElevated   = Color(hex: "1B2240")
    static let bgInput      = Color(hex: "F0EFE2")
    static let bgLight      = Color(hex: "F8F7F0")
    
    // Text Tokens
    static let textPrimary   = Color(hex: "F0EFE2")
    static let textSecondary = Color(hex: "A8A090")
    static let textTertiary  = Color(hex: "6B6860")
    static let textDisabled  = Color(hex: "4A4640")
    
    // Feedback
    static let feedbackInfo    = Color(hex: "1E54B7")
    static let feedbackError   = Color(hex: "D44333")
    static let feedbackSuccess = Color(hex: "3AA76D")
    static let feedbackWarning = Color(hex: "ED8E33")
    
    // Stroke
    static let strokeDefault = Color(hex: "343E1B").opacity(0.15)
    static let strokeActive  = Color(hex: "C8A96E")
    
    // Dream Theme Colors (for ring visualization)
    static let themeWater    = Color(hex: "4A7FB5")
    static let themeNature   = Color(hex: "5B8C5A")
    static let themeFire     = Color(hex: "C8956E")
    static let themeSurreal  = Color(hex: "6B5B95")
    static let themeNeutral  = Color(hex: "8A8880")
    
    // Hex initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography
// Heading: Pangaia (or system serif fallback)
// Body: Inter (or system sans fallback)

struct DreamTypography {
    // Headings (Pangaia / System Serif)
    static func h2(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 32, weight: .regular, design: .serif))
            .tracking(-0.2)
            .lineSpacing(32 * 0.15)
    }
    
    static func h3(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 24, weight: .regular, design: .serif))
            .tracking(-0.2)
            .lineSpacing(24 * 0.2)
    }
    
    static func h4(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 21, weight: .regular, design: .serif))
            .lineSpacing(21 * 0.25)
    }
    
    static func h5(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 18, weight: .regular, design: .serif))
            .lineSpacing(18 * 0.3)
    }
    
    // Body (Inter / System Sans)
    static let body1 = Font.system(size: 14, weight: .regular, design: .default)
    static let body2 = Font.system(size: 12, weight: .regular, design: .default)
    static let body3 = Font.system(size: 11, weight: .regular, design: .default)
    static let subtext = Font.system(size: 10, weight: .regular, design: .default)
    static let buttonLarge = Font.system(size: 14, weight: .semibold, design: .default)
    static let buttonSmall = Font.system(size: 11, weight: .semibold, design: .default)
    static let overline = Font.system(size: 10, weight: .medium, design: .default)
}

// MARK: - Spacing (4px base grid)

struct Space {
    static let xs:  CGFloat = 4
    static let sm:  CGFloat = 8
    static let md:  CGFloat = 16
    static let lg:  CGFloat = 24
    static let xl:  CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radii

struct Radius {
    static let sm:   CGFloat = 8
    static let md:   CGFloat = 12
    static let lg:   CGFloat = 16
    static let xl:   CGFloat = 24
    static let full: CGFloat = 9999
}

// MARK: - Shadows

extension View {
    func shadowSm() -> some View {
        self.shadow(color: Color.midnight.opacity(0.08), radius: 4, x: 0, y: 2)
    }
    
    func shadowMd() -> some View {
        self.shadow(color: Color.midnight.opacity(0.12), radius: 8, x: 0, y: 4)
    }
    
    func shadowLg() -> some View {
        self.shadow(color: Color.midnight.opacity(0.16), radius: 16, x: 0, y: 8)
    }
    
    func shadowGlow() -> some View {
        self.shadow(color: Color.gold.opacity(0.3), radius: 6, x: 0, y: 4)
    }
}

// MARK: - Gradients

struct DreamGradients {
    static let midnightToTwilight = LinearGradient(
        colors: [.midnight, .twilight],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let warmPaywall = LinearGradient(
        colors: [.cloud, Color(hex: "E8D5B0")],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let goldShimmer = LinearGradient(
        colors: [Color.gold.opacity(0.1), Color.gold.opacity(0.05), Color.gold.opacity(0.1)],
        startPoint: .leading,
        endPoint: .trailing
    )
}
