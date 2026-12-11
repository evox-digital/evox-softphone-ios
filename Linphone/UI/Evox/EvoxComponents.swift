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
import linphonesw

// FORK: shared EVOX layout pieces (PRD section 7.1). Only EvoxColors/EvoxFont are used here.
enum EvoxAccountLabels {
	static func displayName(_ account: AccountModel) -> String {
		account.displayName
	}

	static func service(_ account: AccountModel) -> String {
		let identity = account.account.params?.identityAddress
		let displayName = identity?.displayName ?? account.displayName
		let service = displayName.components(separatedBy: " - ").first ?? ""
		if !service.isEmpty && service != displayName {
			return service
		}
		return serviceForDomain(identity?.domain)
	}

	static func user(_ account: AccountModel) -> String {
		let identity = account.account.params?.identityAddress
		let displayName = identity?.displayName ?? account.displayName
		let parts = displayName.components(separatedBy: " - ")
		if parts.count > 1, let user = parts.last, !user.isEmpty {
			return user
		}
		if let username = identity?.username, !username.isEmpty {
			return username
		}
		return identity?.asStringUriOnly() ?? ""
	}

	static func serviceForDomain(_ domain: String?) -> String {
		switch domain {
		case "sip.evox.net.br":
			return String(localized: "evox_home_service_line")
		case "suite.evox.net.br":
			return String(localized: "evox_home_service_pabx")
		default:
			return domain ?? String(localized: "evox_home_service_unknown")
		}
	}

	static func service(for address: Address?) -> String {
		guard let address = address else { return "" }
		let account = LinphoneUtils.getAccountForAddress(address: address)
		let displayName = account?.params?.identityAddress?.displayName ?? ""
		let service = displayName.components(separatedBy: " - ").first ?? ""
		if !service.isEmpty && service != displayName {
			return service
		}
		return serviceForDomain(account?.params?.identityAddress?.domain ?? address.domain)
	}

	static func user(for address: Address?) -> String {
		guard let address = address else { return "" }
		let account = LinphoneUtils.getAccountForAddress(address: address)
		let displayName = account?.params?.identityAddress?.displayName ?? ""
		let parts = displayName.components(separatedBy: " - ")
		if parts.count > 1, let user = parts.last, !user.isEmpty {
			return user
		}
		return address.username ?? account?.params?.identityAddress?.username ?? ""
	}
}

enum EvoxFormat {
	static func duration(_ seconds: Int) -> String {
		let hours = seconds / 3600
		let minutes = (seconds % 3600) / 60
		let secs = seconds % 60
		if hours > 0 {
			return String(format: "%02d:%02d:%02d", hours, minutes, secs)
		}
		return String(format: "%02d:%02d", minutes, secs)
	}

	static func callTime(_ date: time_t) -> String {
		let formatter = DateFormatter()
		formatter.timeStyle = .short
		return formatter.string(from: Date(timeIntervalSince1970: TimeInterval(date)))
	}

	static func initials(_ value: String) -> String {
		let digits = value.filter { $0.isNumber }
		if !digits.isEmpty && value.rangeOfCharacter(from: .letters) == nil {
			return String(digits.suffix(2))
		}
		let words = value.split(separator: " ").filter { $0.contains(where: { $0.isLetter || $0.isNumber }) }
		if words.isEmpty { return "?" }
		if words.count == 1 { return String(words[0].prefix(2)).uppercased() }
		return (String(words[0].prefix(1)) + String(words[1].prefix(1))).uppercased()
	}
}

struct EvoxRingsBackground: View {
	var diameter: CGFloat = 260
	var offset: CGSize = .zero

	var body: some View {
		ZStack {
			Circle()
				.stroke(EvoxColors.rings, lineWidth: 2)
				.frame(width: diameter * 0.55, height: diameter * 0.55)
				.opacity(0.7)
			Circle()
				.stroke(EvoxColors.rings, lineWidth: 1.5)
				.frame(width: diameter * 0.78, height: diameter * 0.78)
				.opacity(0.4)
			Circle()
				.stroke(EvoxColors.rings, lineWidth: 1)
				.frame(width: diameter, height: diameter)
				.opacity(0.2)
		}
		.frame(width: diameter, height: diameter)
		.offset(offset)
		.allowsHitTesting(false)
		.accessibilityHidden(true)
	}
}

struct EvoxScreenBackground: View {
	@Environment(\.colorScheme) private var colorScheme

	var body: some View {
		ZStack {
			EvoxColors.background.ignoresSafeArea()
			if colorScheme == .dark {
				GeometryReader { geometry in
					EvoxRingsBackground(
						diameter: 260,
						offset: CGSize(width: geometry.size.width / 2 + 90, height: -70)
					)
					.position(x: geometry.size.width, y: 0)
				}
				.ignoresSafeArea()
			}
		}
	}
}

struct EvoxStatusDot: View {
	let color: Color

	var body: some View {
		Circle()
			.fill(color)
			.frame(width: 8, height: 8)
			.accessibilityHidden(true)
	}
}

struct EvoxDefaultBadge: View {
	var body: some View {
		Text("evox_home_default_badge")
			.font(EvoxFont.semibold(11))
			.foregroundStyle(EvoxColors.accent)
			.padding(.horizontal, 8)
			.padding(.vertical, 3)
			.background(Capsule().fill(Color.white))
	}
}

enum EvoxLineStatus {
	case connected
	case connecting
	case failed
}

struct EvoxLineData: Identifiable {
	let id: String
	let service: String
	let user: String
	let isDefault: Bool
	let status: EvoxLineStatus
}

struct EvoxAccountChoice: Identifiable {
	let id: String
	let service: String
	let user: String
	let isDefault: Bool
	let account: Account?
}

struct EvoxLineCard: View {
	let line: EvoxLineData
	let onTap: () -> Void

	private var isDefault: Bool { line.isDefault }

	private var cardBackground: Color {
		isDefault ? EvoxColors.accent : EvoxColors.surfaceAlt
	}

	private var primaryText: Color {
		isDefault ? EvoxColors.onAccent : EvoxColors.text
	}

	private var secondaryText: Color {
		isDefault ? EvoxColors.onAccentSecondary : EvoxColors.textSecondary
	}

	private var statusColor: Color {
		switch line.status {
		case .connected, .connecting:
			return EvoxColors.callGreenText
		case .failed:
			return EvoxColors.callRedText
		}
	}

	private var statusLabel: String {
		switch line.status {
		case .connected:
			return String(localized: "evox_home_status_connected")
		case .failed:
			return String(localized: "evox_home_status_failed")
		case .connecting:
			return String(localized: "evox_home_status_connecting")
		}
	}

	var body: some View {
		Button(action: onTap) {
			VStack(alignment: .leading, spacing: 14) {
				HStack {
					Image("phone")
						.renderingMode(.template)
						.resizable()
						.foregroundStyle(isDefault ? EvoxColors.onAccent : EvoxColors.accentText)
						.frame(width: 22, height: 22)
					Spacer()
					if isDefault {
						EvoxDefaultBadge()
					}
				}

				VStack(alignment: .leading, spacing: 2) {
					Text(line.service)
						.font(EvoxFont.body(13))
						.foregroundStyle(secondaryText)
						.lineLimit(1)
					Text(line.user)
						.font(EvoxFont.cardTitle(17))
						.foregroundStyle(primaryText)
						.lineLimit(1)
				}

				HStack(spacing: 6) {
					EvoxStatusDot(color: isDefault ? EvoxColors.onAccent : statusColor)
					Text(statusLabel)
						.font(EvoxFont.caption(12))
						.foregroundStyle(isDefault ? EvoxColors.onAccentSecondary : statusColor)
						.lineLimit(1)
				}
			}
			.padding(16)
			.frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
			.background(
				RoundedRectangle(cornerRadius: 20)
					.fill(cardBackground)
			)
			.overlay(
				RoundedRectangle(cornerRadius: 20)
					.stroke(isDefault ? Color.clear : EvoxColors.border, lineWidth: 1)
			)
		}
		.buttonStyle(.plain)
		.accessibilityElement(children: .combine)
	}
}

struct EvoxRecentRowData: Identifiable {
	let id = UUID()
	let title: String
	let address: String
	let typeLabel: String
	let service: String
	let timeLabel: String
	let missed: Bool
	let outgoing: Bool
}

struct EvoxRecentRow: View {
	let row: EvoxRecentRowData
	let onTap: () -> Void

	private var avatarBackground: Color {
		if row.missed { return EvoxColors.avatarMissedBackground }
		if row.outgoing { return EvoxColors.avatarNeutralBackground }
		return EvoxColors.avatarSuccessBackground
	}

	private var avatarText: Color {
		if row.missed { return EvoxColors.avatarMissedText }
		if row.outgoing { return EvoxColors.avatarNeutralText }
		return EvoxColors.avatarSuccessText
	}

	var body: some View {
		Button(action: onTap) {
			HStack(spacing: 12) {
				Text(EvoxFormat.initials(row.title.isEmpty ? row.address : row.title))
					.font(EvoxFont.semibold(13))
					.foregroundStyle(avatarText)
					.frame(width: 38, height: 38)
					.background(Circle().fill(avatarBackground))

				VStack(alignment: .leading, spacing: 2) {
					Text(row.title.isEmpty ? row.address : row.title)
						.font(EvoxFont.semibold(15))
						.foregroundStyle(row.missed ? EvoxColors.callRedText : EvoxColors.text)
						.lineLimit(1)
					HStack(spacing: 4) {
						Text(row.typeLabel)
						Text("·")
						Text(row.service)
							.foregroundStyle(row.service == String(localized: "evox_home_service_pabx") ? EvoxColors.pabxText : EvoxColors.accentText)
					}
					.font(EvoxFont.caption(12))
					.foregroundStyle(EvoxColors.textTertiary)
					.lineLimit(1)
				}

				Spacer(minLength: 8)

				Text(row.timeLabel)
					.font(EvoxFont.caption(12))
					.foregroundStyle(EvoxColors.textTertiary)
			}
			.padding(.horizontal, 16)
			.padding(.vertical, 12)
			.contentShape(Rectangle())
		}
		.buttonStyle(.plain)
		.accessibilityElement(children: .combine)
	}
}

struct EvoxSectionLabel: View {
	let key: LocalizedStringKey

	var body: some View {
		Text(key)
			.font(EvoxFont.semibold(12))
			.foregroundStyle(EvoxColors.textTertiary)
			.textCase(.uppercase)
			.tracking(0.7)
	}
}

struct EvoxSettingsRowButton: View {
	let icon: String
	let title: LocalizedStringKey
	let summary: String?
	let onTap: () -> Void

	var body: some View {
		Button(action: onTap) {
			HStack(spacing: 12) {
				Image(icon)
					.renderingMode(.template)
					.resizable()
					.foregroundStyle(EvoxColors.accentText)
					.frame(width: 20, height: 20)
				VStack(alignment: .leading, spacing: 2) {
					Text(title)
						.font(EvoxFont.medium(15))
						.foregroundStyle(EvoxColors.text)
					if let summary = summary {
						Text(summary)
							.font(EvoxFont.caption(12))
							.foregroundStyle(EvoxColors.textTertiary)
							.lineLimit(2)
					}
				}
				Spacer(minLength: 8)
				Image("caret-right")
					.renderingMode(.template)
					.resizable()
					.foregroundStyle(EvoxColors.textTertiary)
					.frame(width: 18, height: 18)
			}
			.padding(.horizontal, 16)
			.padding(.vertical, 14)
			.contentShape(Rectangle())
		}
		.buttonStyle(.plain)
		.accessibilityElement(children: .combine)
	}
}

struct EvoxBackButton: View {
	let action: () -> Void

	var body: some View {
		Button(action: action) {
			Image("caret-left")
				.renderingMode(.template)
				.resizable()
				.foregroundStyle(EvoxColors.text)
				.frame(width: 24, height: 24)
				.frame(width: 44, height: 44)
				.contentShape(Rectangle())
		}
		.buttonStyle(.plain)
		.accessibilityLabel(Text("evox_back"))
	}
}

struct EvoxPrimaryButtonStyle: ButtonStyle {
	let background: Color
	let foreground: Color

	func makeBody(configuration: Configuration) -> some View {
		configuration.label
			.font(EvoxFont.semibold(16))
			.foregroundStyle(foreground)
			.frame(maxWidth: .infinity)
			.frame(height: 56)
			.background(RoundedRectangle(cornerRadius: 28).fill(background))
			.opacity(configuration.isPressed ? 0.85 : 1)
	}
}
