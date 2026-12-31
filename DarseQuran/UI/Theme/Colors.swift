import SwiftUI
import UIKit

/*
 * The app's colours, ported 1:1 from Android's Theme.kt: the Material 3 scheme (light and dark) and the brand colours
 * outside it. Each token is a dynamic colour, so it follows the in-app appearance choice (applied at the root with
 * preferredColorScheme) as well as the phone's.
 */

extension UIColor {
    /// 0xRRGGBB or 0xAARRGGBB.
    convenience init(hex: UInt32) {
        let hasAlpha = hex > 0xFFFFFF
        let a = hasAlpha ? CGFloat((hex >> 24) & 0xFF) / 255 : 1
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: a
        )
    }
}

extension Color {
    init(hex: UInt32) { self.init(uiColor: UIColor(hex: hex)) }

    /// A colour that is [light] in light mode and [dark] in dark mode.
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

/// The Material colour scheme roles the app uses (MaterialTheme.colorScheme on Android).
enum Scheme {
    static let primary = Color.dynamic(0x0A4936, 0xB7D9C8)
    static let onPrimary = Color.dynamic(0xFFFFFF, 0x073D2D)
    static let primaryContainer = Color.dynamic(0xF1EAD8, 0x292515)
    static let onPrimaryContainer = Color.dynamic(0x0A4936, 0xB7D9C8)
    static let secondary = Color.dynamic(0x96700F, 0xE2BD58)
    static let onSecondary = Color.dynamic(0xFFFFFF, 0x073D2D)
    static let secondaryContainer = Color.dynamic(0xF1EAD8, 0x292515)
    static let onSecondaryContainer = Color.dynamic(0x765508, 0xF0D587)
    static let tertiary = Color.dynamic(0x11634B, 0xD3E9DD)
    static let onTertiary = Color.dynamic(0xFFFFFF, 0x073D2D)
    static let tertiaryContainer = Color.dynamic(0xD1FAE5, 0x064E3B)
    static let onTertiaryContainer = Color.dynamic(0x064E3B, 0xD1FAE5)
    static let background = Color.dynamic(0xF7F4EC, 0x0D1713)
    static let onBackground = Color.dynamic(0x18251F, 0xEDF3EE)
    static let surface = Color.dynamic(0xF7F4EC, 0x0D1713)
    static let onSurface = Color.dynamic(0x18251F, 0xEDF3EE)
    static let surfaceVariant = Color.dynamic(0xEBE5D6, 0x24382E)
    static let onSurfaceVariant = Color.dynamic(0x59665F, 0xAAB8B0)
    static let surfaceContainerLowest = Color.dynamic(0xFFFDF8, 0x14221B)
    static let surfaceContainerLow = Color.dynamic(0xFBF8F0, 0x14221B)
    static let surfaceContainer = Color.dynamic(0xF4F0E5, 0x1A2A22)
    static let surfaceContainerHigh = Color.dynamic(0xF1EAD8, 0x1F3228)
    static let surfaceContainerHighest = Color.dynamic(0xEBE5D6, 0x24382E)
    static let outline = Color.dynamic(0xB5AA8E, 0x5A7265)
    static let outlineVariant = Color.dynamic(0xE2DAC6, 0x30463A)
    static let error = Color.dynamic(0xB3261E, 0xF2B8B5)
    static let onError = Color.dynamic(0xFFFFFF, 0x601410)
    static let errorContainer = Color.dynamic(0xFEE2E2, 0x450A0A)
    static let onErrorContainer = Color.dynamic(0x7F1D1D, 0xFEE2E2)
    static let inverseSurface = Color.dynamic(0x14221B, 0xEDF3EE)
    static let inverseOnSurface = Color.dynamic(0xEDF3EE, 0x14221B)
    static let inversePrimary = Color.dynamic(0xB7D9C8, 0x0A4936)
}

/// Brand colours outside the Material roles: emerald surfaces, gold accents, status tones (BrandColors on Android).
enum Brand {
    static let gold = Color.dynamic(0x96700F, 0xE2BD58)
    /// Decorative gold and gold buttons on emerald (--gold-bright).
    static let goldSoft = Color(hex: 0xD8AE45)
    /// Gold text on emerald (--gold-light).
    static let goldLight = Color(hex: 0xE7C76A)
    /// Text on a gold surface.
    static let onGold = Color(hex: 0x073D2D)
    /// The hero gradient, corner to corner: hero, heroMid, heroDeep; the same in light and dark.
    static let hero = Color(hex: 0x073D2D)
    static let heroMid = Color(hex: 0x0A4936)
    static let heroDeep = Color(hex: 0x042A1F)
    static let onHero = Color.white
    static let onHeroMuted = Color.white.opacity(0.75)
    static let success = Color.dynamic(0x064E3B, 0xD1FAE5)
    static let successContainer = Color.dynamic(0xD1FAE5, 0x064E3B)
    static let warning = Color.dynamic(0x78350F, 0xFEF3C7)
    static let warningContainer = Color.dynamic(0xFEF3C7, 0x451A03)
    /// The website's info tone is violet.
    static let info = Color.dynamic(0x4C1D95, 0xEDE9FE)
    static let infoContainer = Color.dynamic(0xEDE9FE, 0x2E1065)
    static let danger = Color.dynamic(0x7F1D1D, 0xFEE2E2)
    static let dangerContainer = Color.dynamic(0xFEE2E2, 0x450A0A)
    static let outlineSoft = Color.dynamic(0xE2DAC6, 0x30463A)
    /// Call-to-action buttons: solid emerald with white text (--primary-solid), the same in light and dark.
    static let cta = Color(hex: 0x0A4936)
    static let onCta = Color.white
    /// The thin band shown while the debug build is on staging.
    static let stagingAmber = Color(hex: 0xB45309)
    /// The card's soft shadow (black at 12%).
    static let cardShadow = Color.black.opacity(0.12)
}

/// Colours that are the same in light and dark: the hero's ivory tile, the experience band and WhatsApp's green.
enum FixedColors {
    static let ivory = Color(hex: 0xFFFDF8)
    static let bandEdge = Color(hex: 0xB78A2A)
    static let whatsApp = Color(hex: 0x25D366)
}
