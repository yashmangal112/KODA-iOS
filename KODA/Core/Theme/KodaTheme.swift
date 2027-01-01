import SwiftUI

/// KODA Design System — mirrors `constants/theme.js` from KODA-master-Android.
///
/// Using a centralized theme makes SwiftUI views clean, consistent, and easy to
/// update. Colors use exact hex values from the Android design tokens.
enum KodaColors {
    static let background = Color(hex: "#0D0D0D")
    static let backgroundMain = Color(hex: "#131313")
    static let surface = Color(hex: "#1A1A1A")
    static let surfaceLow = Color(hex: "#1C1B1B")
    static let surfaceContainer = Color(hex: "#201F1F")
    static let surfaceHigh = Color(hex: "#2A2A2A")
    static let surfaceHighest = Color(hex: "#353534")
    static let card = Color(hex: "#141414")

    static let brandOrange = Color(hex: "#FF5C3A")
    static let orangeLight = Color(hex: "#FF8C6B")
    static let orangeDark = Color(hex: "#5C0C00")
    static let primaryPeach = Color(hex: "#FFB4A4")

    static let white = Color.white
    static let onSurface = Color(hex: "#E5E2E1")
    static let onSurfaceVariant = Color(hex: "#E3BEB6").opacity(0.70)
    static let onSurfaceVariantSoft = Color(hex: "#E3BEB6").opacity(0.60)
    static let onSurfaceVariantDim = Color(hex: "#E3BEB6").opacity(0.40)
    static let muted = Color(hex: "#888780")

    static let success = Color(hex: "#00C98B")
    static let teal = Color(hex: "#3AE0A0")
    static let danger = Color(hex: "#E24B4A")
    static let errorSoft = Color(hex: "#FFB4AB")
    static let voiceBlue = Color(hex: "#60A5FA")
    static let voicePurple = Color(hex: "#C084FC")
    static let statusGreenDark = Color(hex: "#008357")
    static let statusRustDark = Color(hex: "#822D14")
    static let inactiveDot = Color(hex: "#5B403B")
    static let signalYellow = Color(hex: "#EAB308")

    static let border = Color.white.opacity(0.08)
    static let borderSubtle = Color.white.opacity(0.05)
    static let navBorder = Color.white.opacity(0.06)
    static let buttonTextDark = Color(hex: "#0D0D0D")
}

enum KodaRadii {
    static let card: CGFloat = 16
    static let cardCompact: CGFloat = 12
    static let button: CGFloat = 12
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
    static let pageMargin: CGFloat = 24
}

enum KodaLayout {
    static let tabBarHeight: CGFloat = 72
    static let recordButtonSize: CGFloat = 64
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
/// If you add `SpaceGrotesk-*.ttf` files to `Resources/Fonts/` and register them
/// in `Info.plist`, this automatically picks them up; otherwise it falls back
/// cleanly to San Francisco (iOS system font) so the build never fails.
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
