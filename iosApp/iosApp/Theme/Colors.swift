import SwiftUI

extension Color {
    // MARK: - Light Theme Color Definitions

    static let gitHubPrimaryLight = Color(hex: "0969DA")
    static let gitHubErrorLight = Color(hex: "CF222E")
    static let gitHubSuccessLight = Color(hex: "1A7F37")
    static let gitHubBackgroundLight = Color(hex: "FFFFFF")
    static let gitHubSurfaceLight = Color(hex: "F6F8FA")
    static let gitHubOnSurfaceLight = Color(hex: "57606A")
    static let gitHubOnSurfaceVariantLight = Color(hex: "8C959F")
    static let gitHubBorderLight = Color(hex: "D0D7DE")

    // MARK: - Dark Theme Color Definitions

    static let gitHubPrimaryDark = Color(hex: "58A6FF")
    static let gitHubErrorDark = Color(hex: "FF7B72")
    static let gitHubSuccessDark = Color(hex: "3FB950")
    static let gitHubBackgroundDark = Color(hex: "0D1117")
    static let gitHubSurfaceDark = Color(hex: "161B22")
    static let gitHubOnSurfaceDark = Color(hex: "8B949E")
    static let gitHubOnSurfaceVariantDark = Color(hex: "6E7681")
    static let gitHubBorderDark = Color(hex: "30363D")

    // MARK: - Special Colors

    static let starYellowLight = Color(hex: "FFAA00")
    static let starYellowDark = Color(hex: "E3B341")

    // MARK: - Adaptive Colors (Auto Dark Mode)

    static let gitHubPrimary = Color(light: gitHubPrimaryLight, dark: gitHubPrimaryDark)
    static let gitHubError = Color(light: gitHubErrorLight, dark: gitHubErrorDark)
    static let gitHubSuccess = Color(light: gitHubSuccessLight, dark: gitHubSuccessDark)
    static let gitHubBackground = Color(light: gitHubBackgroundLight, dark: gitHubBackgroundDark)
    static let gitHubSurface = Color(light: gitHubSurfaceLight, dark: gitHubSurfaceDark)
    static let gitHubOnSurface = Color(light: gitHubOnSurfaceLight, dark: gitHubOnSurfaceDark)
    static let gitHubOnSurfaceVariant = Color(light: gitHubOnSurfaceVariantLight, dark: gitHubOnSurfaceVariantDark)
    static let gitHubBorder = Color(light: gitHubBorderLight, dark: gitHubBorderDark)
    static let starYellow = Color(light: starYellowLight, dark: starYellowDark)

    // MARK: - Helper Initializer

    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traitCollection in
            switch traitCollection.userInterfaceStyle {
            case .dark:
                return UIColor(dark)
            default:
                return UIColor(light)
            }
        })
    }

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
