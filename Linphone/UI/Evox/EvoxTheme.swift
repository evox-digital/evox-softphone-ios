/*
 * Copyright (c) 2026 EVOX.
 *
 * This file is part of the EVOX Fone fork of linphone-iphone.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 */

import SwiftUI
import UIKit

// FORK: EVOX layout tokens and appearance (PRD section 7.1).
enum EvoxAppearance: String, CaseIterable, Identifiable {
	case dark
	case light

	var id: String { rawValue }

	var colorScheme: ColorScheme {
		self == .dark ? .dark : .light
	}

	var titleKey: LocalizedStringKey {
		self == .dark ? "evox_appearance_dark" : "evox_appearance_light"
	}

	var summaryKey: LocalizedStringKey {
		self == .dark ? "evox_appearance_dark_summary" : "evox_appearance_light_summary"
	}
}

final class EvoxAppearanceStore: ObservableObject {
	static let shared = EvoxAppearanceStore()

	private let storageKey = "evox_appearance"

	@Published var appearance: EvoxAppearance {
		didSet { UserDefaults.standard.set(appearance.rawValue, forKey: storageKey) }
	}

	private init() {
		let stored = UserDefaults.standard.string(forKey: storageKey)
		appearance = EvoxAppearance(rawValue: stored ?? "") ?? .dark
	}
}

enum EvoxColors {
	static let background = dynamic(light: 0xF7F2F5, dark: 0x14060E)
	static let surface = dynamic(light: 0xFFFFFF, dark: 0x1D0A16)
	static let surfaceAlt = dynamic(light: 0xFFFFFF, dark: 0x24101C)
	static let surfaceMuted = dynamic(light: 0xF3E6EE, dark: 0x2E0F22)
	static let border = dynamic(light: 0xEADFE6, dark: 0x3F1C31)
	static let borderSubtle = dynamic(light: 0xEADFE6, dark: 0x2E1424)

	// Bottom navigation bar (PRD 7.1): mirrors evox_nav_* from the Android tokens.
	static let navBackground = dynamic(light: 0xFFFFFF, dark: 0x1D0A16)
	static let navBorder = dynamic(light: 0xEADFE6, dark: 0x2A1220)
	static let navInactive = dynamic(light: 0x6B5E6B, dark: 0xBFA8B5)

	static let text = dynamic(light: 0x1D1020, dark: 0xFFFFFF)
	static let textSecondary = dynamic(light: 0x5E5160, dark: 0xD9C4D0)
	static let textTertiary = dynamic(light: 0x6B5E6B, dark: 0xBFA8B5)

	static let accent = Color(hex: "#BF1276")
	static let accentText = dynamic(light: 0xBF1276, dark: 0xFF7AA8)
	static let onAccent = Color.white
	static let onAccentSecondary = Color(hex: "#FBE3EF")

	static let callGreen = Color(hex: "#15803D")
	static let callGreenText = dynamic(light: 0x2C7A4F, dark: 0x9EE6BE)
	static let callRed = Color(hex: "#D92D3A")
	static let callRedText = dynamic(light: 0xB42330, dark: 0xFF8A94)

	static let avatarNeutralBackground = dynamic(light: 0xF3E6EE, dark: 0x3A1530)
	static let avatarNeutralText = dynamic(light: 0x8E0D58, dark: 0xFF9CC0)
	static let avatarMissedBackground = dynamic(light: 0xFDE8EA, dark: 0x3D1218)
	static let avatarMissedText = dynamic(light: 0xB42330, dark: 0xFF8A94)
	static let avatarSuccessBackground = dynamic(light: 0xE8F5EE, dark: 0x12301F)
	static let avatarSuccessText = dynamic(light: 0x1E7A48, dark: 0x8FF0BC)

	static let pabxText = dynamic(light: 0x5B3FA8, dark: 0xB9A6F2)
	static let rings = Color(hex: "#BF1276")
	static let ringsSecondary = Color(hex: "#F82862")

	static let sheetBackground = surface
	static let keypadBackground = dynamic(light: 0xFFFFFF, dark: 0x24101C)
	static let keypadBorder = border
	static let keypadSecondary = textSecondary

	// In-call screen (PRD 7.1): light theme uses the solid magenta background.
	static let callScreenBackground = dynamic(light: 0xBF1276, dark: 0x14060E)
	static let callTitle = Color.white
	static let callLineText = Color.white
	static let callLineDot = dynamic(light: 0xFFFFFF, dark: 0xF82862)
	static let callNumber = dynamic(light: 0xFBE3EF, dark: 0xD9C4D0)
	static let callTimer = dynamic(light: 0xFFFFFF, dark: 0xFF7AA8)
	static let callPanelBackground = dynamic(light: 0xFFFFFF, dark: 0x1D0A16)
	static let callPanelBorder = dynamic(light: 0xFFFFFF, dark: 0x3F1C31)
	static let callControlBackground = dynamic(light: 0xF3E6EE, dark: 0x2E0F22)
	static let callControlIcon = dynamic(light: 0x8E0D58, dark: 0xFFFFFF)
	static let callControlLabel = dynamic(light: 0x3A2A35, dark: 0xE9D6E1)
	static let callControlActiveBackground = Color(hex: "#BF1276")
	static let callControlActiveIcon = Color.white
	static let callHangupBackground = dynamic(light: 0x2A0B1E, dark: 0xD92D3A)
	static let callHangupText = Color.white
	static let callHangupIcon = dynamic(light: 0xFF5A66, dark: 0xFFFFFF)

	private static func dynamic(light: UInt32, dark: UInt32) -> Color {
		Color(UIColor { traits in
			UIColor(evoxHex: traits.userInterfaceStyle == .dark ? dark : light)
		})
	}
}

enum EvoxFont {
	static func title(_ size: CGFloat) -> Font {
		.custom("Poppins-SemiBold", size: size, relativeTo: .title)
	}

	static func section(_ size: CGFloat = 18) -> Font {
		.custom("Poppins-SemiBold", size: size, relativeTo: .headline)
	}

	static func cardTitle(_ size: CGFloat = 17) -> Font {
		.custom("Poppins-SemiBold", size: size, relativeTo: .headline)
	}

	static func body(_ size: CGFloat = 15) -> Font {
		.custom("Inter-Regular", size: size, relativeTo: .body)
	}

	static func medium(_ size: CGFloat = 15) -> Font {
		.custom("Inter-Medium", size: size, relativeTo: .body)
	}

	static func semibold(_ size: CGFloat = 15) -> Font {
		.custom("Inter-SemiBold", size: size, relativeTo: .body)
	}

	static func caption(_ size: CGFloat = 12) -> Font {
		.custom("Inter-Regular", size: size, relativeTo: .caption)
	}

	static func digits(_ size: CGFloat = 26) -> Font {
		.custom("Poppins-Medium", size: size, relativeTo: .title)
	}
}

extension UIColor {
	convenience init(evoxHex: UInt32) {
		let red = CGFloat((evoxHex >> 16) & 0xFF) / 255
		let green = CGFloat((evoxHex >> 8) & 0xFF) / 255
		let blue = CGFloat(evoxHex & 0xFF) / 255
		self.init(red: red, green: green, blue: blue, alpha: 1)
	}
}
