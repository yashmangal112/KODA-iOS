import SwiftUI

/// KODA Design System — refined palette combining the original Android tokens
/// with the HTML home-screen design sheet:
/// - Smooth, vibrant `#FF5C3A` coral-orange (avoiding muddy dark-brown contrast)
/// - Rich dark surfaces (`#121214` canvas, `#1B1B1D` cards, `#262628` pills)
/// - Vibrant meeting card edge palette (`#FF5C3A` exclusively for live meetings)
enum KodaColors {
    static let background = Color(hex: "#0B0B0E")
    static let backgroundMain = Color(hex: "#121214")
    static let surface = Color(hex: "#18181A")
    static let surfaceLow = Color(hex: "#1B1B1D")
    static let surfaceContainer = Color(hex: "#1B1B1D")
    static let surfaceHigh = Color(hex: "#262628")
    static let surfaceHighest = Color(hex: "#2E2E32")
    static let card = Color(hex: "#1B1B1D")

    // Smooth coral-orange brand accent (no heavy dark brown muddiness)
    static let brandOrange = Color(hex: "#FF5C3A")
    static let brandOrangeSoft = Color(hex: "#FF7254")
    static let liveCoral = Color(hex: "#FF6A5A")
    static let orangeLight = Color(hex: "#FF8C6B")
    static let orangeDark = Color(hex: "#3A0F05")
    static let orangeOnFill = Color.white
    static let primaryPeach = Color(hex: "#FFB4A4")

    // Text
    static let white = Color.white
    static let onSurface = Color(hex: "#ECEBE8")
    static let onSurfaceMuted = Color(hex: "#D4D0CB")
    static let onSurfaceVariant = Color(hex: "#B49A92")
    static let onSurfaceVariantSoft = Color(hex: "#B49A92").opacity(0.78)
    static let onSurfaceVariantDim = Color(hex: "#8D8782")
    static let muted = Color(hex: "#B49A92")

    // Status & Semantics
    static let success = Color(hex: "#19E3A0")
    static let deviceGreen = Color(hex: "#3FBF8A")
    static let deviceGreenBright = Color(hex: "#5FD6A4")
    static let teal = Color(hex: "#3FBF8A")
    static let amber = Color(hex: "#F2B84B")
    static let danger = Color(hex: "#FF5C5C")
    static let errorSoft = Color(hex: "#FFB4AB")
    static let voiceBlue = Color(hex: "#4F83F5")
    static let voicePurple = Color(hex: "#B07AF0")
    static let statusGreenDark = Color(hex: "#3FBF8A")
    static let statusRustDark = Color(hex: "#F2B84B")
    static let inactiveDot = Color(hex: "#5B403B")
    static let signalYellow = Color(hex: "#E6B73C")

    // Meeting card vibrant edge colors
    static let edgeLive = Color(hex: "#FF5C3A")     // Exclusively for LIVE meetings
    static let edgeBlue = Color(hex: "#4F83F5")
    static let edgeEmerald = Color(hex: "#19E3A0")
    static let edgePurple = Color(hex: "#B07AF0")
    static let edgePink = Color(hex: "#F472B6")
    static let edgeGold = Color(hex: "#E6B73C")

    static let nonLiveEdgePalette: [Color] = [
        edgeBlue,
        edgeEmerald,
        edgePurple,
        edgePink,
        edgeGold
    ]

    // Speaker avatar colors (matches HTML VC palette)
    static let voiceAvatarColors: [Color] = [
        Color(hex: "#F0733A"),
        Color(hex: "#4F83F5"),
        Color(hex: "#3FBF8A"),
        Color(hex: "#B07AF0"),
        Color(hex: "#F472B6"),
        Color(hex: "#E6B73C")
    ]

    // Borders & dividers
    static let border = Color(hex: "#2A2A2E")
    static let borderSubtle = Color(hex: "#1E1E22")
    static let navBorder = Color(hex: "#26262A")
    static let buttonTextDark = Color.white

    /// Smooth, luminous orange gradient for primary buttons and FABs.
    static let orangeGradient = LinearGradient(
        colors: [brandOrangeSoft, brandOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

enum KodaRadii {
    static let card: CGFloat = 18
    static let cardCompact: CGFloat = 15
    static let button: CGFloat = 14
    static let pill: CGFloat = 999
    static let input: CGFloat = 16
}

enum KodaSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let stackXl: CGFloat = 64
    static let pageMargin: CGFloat = 22
}

enum KodaLayout {
    static let tabBarHeight: CGFloat = 68
    static let recordButtonSize: CGFloat = 58
    static let inputHeight: CGFloat = 56
}

enum KodaSplashTiming {
    static let focalSize: CGFloat = 256
    static let ambientGlowSize: CGFloat = 500
    static let loaderSize: CGFloat = 48
    static let statusInterval: TimeInterval = 3.0
    static let rippleDuration: TimeInterval = 3.0
    static let loaderDuration: TimeInterval = 1.5
    static let fadeInUpDuration: TimeInterval = 1.2
    static let minReadyDuration: TimeInterval = 3.0
}

/// Typography helper matching Space Grotesk weights from Android.
/// If `SpaceGrotesk-*.ttf` files are added to `Resources/Fonts/` and registered
/// in `Info.plist`, this uses them automatically; otherwise it falls back to SF.
enum KodaFont {
    static func regular(_ size: CGFloat) -> Font {
        font(named: "SpaceGrotesk-Regular", size: size, fallbackWeight: .regular)
    }

    static func medium(_ size: CGFloat) -> Font {
        font(named: "SpaceGrotesk-Medium", size: size, fallbackWeight: .medium)
    }

    static func semiBold(_ size: CGFloat) -> Font {
        font(named: "SpaceGrotesk-SemiBold", size: size, fallbackWeight: .semibold)
    }

    static func bold(_ size: CGFloat) -> Font {
        font(named: "SpaceGrotesk-Bold", size: size, fallbackWeight: .bold)
    }

    private static func font(named name: String, size: CGFloat, fallbackWeight: Font.Weight) -> Font {
        #if canImport(UIKit)
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size)
        }
        #endif
        return .system(size: size, weight: fallbackWeight, design: .default)
    }
}

extension Color {
    /// Creates a SwiftUI `Color` from a hex string such as `#FF5C3A` or `FF5C3A`.
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let a, r, g, b: UInt64
        switch cleaned.count {
        case 3:
            (a, r, g, b) = (255, (value >> 8) * 17, (value >> 4 & 0xF) * 17, (value & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, value >> 16, value >> 8 & 0xFF, value & 0xFF)
        case 8:
            (a, r, g, b) = (value >> 24, value >> 16 & 0xFF, value >> 8 & 0xFF, value & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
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
