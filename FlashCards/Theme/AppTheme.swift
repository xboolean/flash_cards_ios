import SwiftUI

extension Color {
    static let appPrimary       = Color(hex: "#D97757")
    static let appBgLight       = Color(hex: "#FAF9F7")
    static let appBgDark        = Color(hex: "#1A1917")
    static let appSurfaceLight  = Color(hex: "#FFFFFF")
    static let appSurfaceDark   = Color(hex: "#252320")
    static let appVariantLight  = Color(hex: "#5C5550")
    static let appVariantDark   = Color(hex: "#B0ABAB")
    static let appOutlineLight  = Color(hex: "#D4CEC8")
    static let appOutlineDark   = Color(hex: "#3D3A36")

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8)  & 0xFF) / 255
        let b = Double(int         & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

struct AppTheme {
    static func background(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? .appBgDark : .appBgLight
    }
    static func surface(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? .appSurfaceDark : .appSurfaceLight
    }
    static func outline(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? .appOutlineDark : .appOutlineLight
    }
    static func variant(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? .appVariantDark : .appVariantLight
    }

    // Inter variable font — weight and optical size via Font.custom
    static func inter(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom("Inter", size: size).weight(weight)
    }
}
