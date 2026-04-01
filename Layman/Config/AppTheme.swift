//
//  AppTheme.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

// MARK: - Color(hex:) Initializer

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255,
                            (int >> 8) * 17,
                            (int >> 4 & 0xF) * 17,
                            (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255,
                            int >> 16,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24,
                            int >> 16 & 0xFF,
                            int >> 8 & 0xFF,
                            int & 0xFF)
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

// MARK: - App Color Palette (from CLAUDE.md)

extension Color {
    /// Accent orange: #E8593C (same in both modes)
    static let accentOrange = Color(hex: "E8593C")

    /// Welcome gradient top
    static let welcomeGradientTop = Color(hex: "F8D5B8")

    /// Welcome gradient bottom
    static let welcomeGradientBottom = Color(hex: "E8815C")

    /// Page / screen background — adaptive
    static let screenBackground = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
        ? UIColor(red: 0.08, green: 0.08, blue: 0.09, alpha: 1) // #141416
        : UIColor(red: 0.98, green: 0.97, blue: 0.95, alpha: 1) // #FAF7F2
    })

    /// Content card background — adaptive
    static let cardBackground = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
        ? UIColor(red: 0.15, green: 0.15, blue: 0.17, alpha: 1) // #26262B
        : UIColor(red: 0.96, green: 0.93, blue: 0.88, alpha: 1) // #F5EDE0
    })

    /// Primary text — adaptive
    static let primaryText = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
        ? UIColor(red: 0.95, green: 0.95, blue: 0.95, alpha: 1) // #F2F2F2
        : UIColor(red: 0.10, green: 0.10, blue: 0.10, alpha: 1) // #1A1A1A
    })

    /// Secondary text — adaptive
    static let secondaryText = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
        ? UIColor(red: 0.60, green: 0.60, blue: 0.62, alpha: 1) // #99999E
        : UIColor(red: 0.54, green: 0.54, blue: 0.54, alpha: 1) // #8A8A8A
    })

    /// Tab bar background — adaptive
    static let tabBarBackground = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
        ? UIColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 1) // #1A1A1E
        : UIColor.white
    })

    /// Border / divider — adaptive
    static let borderDivider = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
        ? UIColor(red: 0.22, green: 0.22, blue: 0.24, alpha: 1) // #38383D
        : UIColor(red: 0.88, green: 0.87, blue: 0.85, alpha: 1) // #E0DDD8
    })

    /// Bot message bubble — adaptive
    static let botBubble = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
        ? UIColor(red: 0.91, green: 0.35, blue: 0.24, alpha: 0.20) // orange 20%
        : UIColor(red: 0.91, green: 0.35, blue: 0.24, alpha: 0.15) // orange 15%
    })
}

// MARK: - Welcome Gradient

extension LinearGradient {
    /// Full-screen gradient used on WelcomeView: peach top → orange bottom.
    static let welcomeGradient = LinearGradient(
        colors: [Color.welcomeGradientTop, Color.welcomeGradientBottom],
        startPoint: .top,
        endPoint: .bottom
    )
}
