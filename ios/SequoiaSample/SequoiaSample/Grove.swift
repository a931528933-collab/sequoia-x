import SwiftUI

enum Grove {
    static let deep = Color(red: 0.106, green: 0.263, blue: 0.196)
    static let leaf = Color(red: 0.455, green: 0.702, blue: 0.541)
    static let cream = Color(red: 0.965, green: 0.949, blue: 0.902)
    static let ink = Color(red: 0.102, green: 0.141, blue: 0.118)
    static let trunk = Color(red: 0.620, green: 0.545, blue: 0.400)

    static func paper(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? deep : cream
    }

    static func label(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? cream : ink
    }

    static func card(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.08) : Color.white.opacity(0.72)
    }
}
