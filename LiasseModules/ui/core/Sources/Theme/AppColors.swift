import SwiftUI

public enum AppColors {
    // MARK: - Brand

    public static let primary = Color(light: 0x73513D, dark: 0xD0A98B)
    public static let secondary = Color(light: 0x958574, dark: 0xB09F8E)
    public static let darkPrimary = Color(hex: 0xD0A98B)

    // MARK: - Text

    public static let textPrimary = Color(light: 0x34291F, dark: 0xF1E8DC)
    public static let textSecondary = Color(light: 0x958574, dark: 0xB5A696)
    public static let textHint = Color(light: 0xA39484, dark: 0x8E8071)

    // MARK: - Backgrounds

    public static let background = Color(light: 0xF8F5EF, dark: 0x16120E)
    public static let surface = Color(light: 0xFFF8E9, dark: 0x201A15)
    public static let surfaceVariant = Color(light: 0xEFE8DE, dark: 0x2E2620)
    public static let inputBackground = Color(light: 0xFFFCF8, dark: 0x1B1511)
    public static let bottomBarBackground = Color(light: 0xFFFCF7, dark: 0x1C1712)
    public static let errorContainer = Color(hex: 0xFFF1ED)
    public static let favoriteBackground = Color(hex: 0xAD3659)

    // MARK: - Borders and accents

    public static let border = Color(light: 0xE8DED2, dark: 0x3F342B)
    public static let outline = Color(light: 0xE8E0D6, dark: 0x5A4C40)
    public static let accent = Color(light: 0xE4D2C2, dark: 0x4A3A2E)
    public static let focused = Color(hex: 0x79543E)

    // MARK: - Error

    public static let error = Color(hex: 0xBA5145)
    public static let delete = Color(hex: 0xBA1A1A)

    // MARK: - On-color

    public static let onPrimary = Color(light: 0xFFF8E9, dark: 0x2A1D13)
    public static let onSecondary = Color(light: 0x34291F, dark: 0x1F1710)
}
