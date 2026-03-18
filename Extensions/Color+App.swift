import SwiftUI

extension Color {
    static let appPrimary = Color(hex: "#E67E22")
    static let appSecondary = Color(hex: "#2980B9")
    static let offerSlotBackground = Color(hex: "#F8F8F8")
    static let governmentBadge = Color(hex: "#27AE60")
}

extension Color {
    init(hex: String) {
        let hexString = hex.replacingOccurrences(of: "#", with: "")
        var int: UInt64 = 0
        Scanner(string: hexString).scanHexInt64(&int)

        let red = Double((int >> 16) & 0xFF) / 255.0
        let green = Double((int >> 8) & 0xFF) / 255.0
        let blue = Double(int & 0xFF) / 255.0

        self.init(UIColor { trait in
            if trait.userInterfaceStyle == .dark {
                return UIColor(
                    red: max(0.0, red * 0.85),
                    green: max(0.0, green * 0.85),
                    blue: max(0.0, blue * 0.85),
                    alpha: 1.0
                )
            }

            return UIColor(red: red, green: green, blue: blue, alpha: 1.0)
        })
    }
}

