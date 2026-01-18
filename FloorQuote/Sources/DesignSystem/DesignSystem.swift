import SwiftUI

// MARK: - Color System
extension Color {
    // Foundation
    static let trueBlack = Color(hex: "#000000")
    static let surface = Color(hex: "#0A0A0A")
    static let glassSurface = Color(hex: "#1C1C1E").opacity(0.92)

    // Accent Palette
    static let primaryBlue = Color(hex: "#0A84FF")
    static let successGreen = Color(hex: "#30D158")
    static let warningAmber = Color(hex: "#FF9F0A")
    static let dangerRed = Color(hex: "#FF453A")

    // Semantic Colors
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.38)
    static let divider = Color.white.opacity(0.12)

    // Surface Condition Colors
    static let conditionClean = Color(hex: "#30D158")
    static let conditionStained = Color(hex: "#FF9F0A")
    static let conditionCoated = Color(hex: "#0A84FF")
    static let conditionCracked = Color(hex: "#FF453A")

    // Helper for hex colors
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography
struct Typography {
    // Type Scale
    static let heroPrice: Font = .system(size: 64, weight: .bold, design: .monospaced)
    static let screenTitle: Font = .system(size: 34, weight: .semibold, design: .rounded)
    static let sectionHeader: Font = .system(size: 20, weight: .semibold)
    static let body: Font = .system(size: 17, weight: .regular)
    static let caption: Font = .system(size: 13, weight: .regular)
    static let badge: Font = .system(size: 12, weight: .medium)

    // Monospaced for numbers
    static let priceMono: Font = .system(size: 17, weight: .regular, design: .monospaced)
    static let priceMonoBold: Font = .system(size: 17, weight: .bold, design: .monospaced)
}

// MARK: - Spacing
struct Spacing {
    static let micro: CGFloat = 4
    static let tight: CGFloat = 8
    static let base: CGFloat = 16
    static let loose: CGFloat = 24
    static let xLoose: CGFloat = 32

    // Corner Radius
    static let radiusSmall: CGFloat = 8
    static let radiusMedium: CGFloat = 12
    static let radiusLarge: CGFloat = 16
    static let radiusFull: CGFloat = 9999
}

// MARK: - Animations
struct Animations {
    // Spring Animation
    static let spring = Animation.spring(
        response: 0.35,
        dampingFraction: 0.75,
        blendDuration: 0
    )

    // Micro-interactions
    static let buttonPress = Animation.spring(response: 0.2, dampingFraction: 0.7)
    static let cardTap = Animation.easeOut(duration: 0.15)

    // Screen transitions
    static let screenSlide = Animation.spring(response: 0.4, dampingFraction: 0.82)

    // AI Analysis
    static let shimmerWave = Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: false)
    static let resultFadeIn = Animation.easeOut(duration: 0.3).delay(0.5)

    // Status timeline
    static let dotFill = Animation.spring(response: 0.5, dampingFraction: 0.68)

    // Confetti
    static let confettiBurst = Animation.interpolatingSpring(stiffness: 150, damping: 12)
}

// MARK: - Haptics
enum HapticFeedback {
    case selection
    case success
    case warning
    case error

    func trigger() {
        switch self {
        case .selection:
            let generator = UISelectionFeedbackGenerator()
            generator.selectionChanged()
        case .success:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        case .warning:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.warning)
        case .error:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
    }
}

// MARK: - Shadow Styles
struct ShadowStyle {
    static func card() -> some View {
        EmptyView()
            .shadow(color: .black.opacity(0.24), radius: 8, x: 0, y: 2)
    }

    static func button() -> some View {
        EmptyView()
            .shadow(color: Color.primaryBlue.opacity(0.32), radius: 12, x: 0, y: 4)
    }

    static func fab() -> some View {
        EmptyView()
            .shadow(color: .black.opacity(0.4), radius: 24, x: 0, y: 8)
    }
}
