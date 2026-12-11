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

// FORK: EVOX home screen ("Line cards", PRD section 7.1).
struct EvoxHomeView: View {
	@ObservedObject private var coreContext = CoreContext.shared
	@ObservedObject var historyViewModel: HistoryListViewModel

	var onOpenSettings: () -> Void = {}
	var onAddLine: () -> Void = {}
	var onOpenDialer: (_ choice: EvoxAccountChoice?, _ number: String?) -> Void = { _, _ in }
	var onSeeAll: () -> Void = {}

	var demo: EvoxDemoData?

	private var lines: [EvoxLineData] {
		if let demo = demo { return demo.lines }
		return coreContext.accounts.map { account in
			EvoxLineData(
				id: account.account.params?.identityAddress?.asStringUriOnly() ?? account.displayName,
				service: EvoxAccountLabels.service(account),
				user: EvoxAccountLabels.user(account),
				isDefault: account.isDefaultAccount,
				status: lineStatus(account)
			)
		}
	}

	private var choices: [EvoxAccountChoice] {
		if let demo = demo { return demo.choices }
		return coreContext.accounts.map { account in
			EvoxAccountChoice(
				id: account.account.params?.identityAddress?.asStringUriOnly() ?? account.displayName,
				service: EvoxAccountLabels.service(account),
				user: EvoxAccountLabels.user(account),
				isDefault: account.isDefaultAccount,
				account: account.account
			)
		}
	}

	private func lineStatus(_ account: AccountModel) -> EvoxLineStatus {
		switch account.registrationState {
		case .Ok, .Progress, .Refreshing:
			return .connected
		case .Failed:
			return .failed
		default:
			return .connecting
		}
	}

	private var recents: [EvoxRecentRowData] {
		if let demo = demo {
			return demo.recents
		}
		return historyViewModel.callLogs.prefix(4).map { log in
			EvoxRecentRowData(
				title: log.addressName,
				address: log.address,
				typeLabel: log.isMissed
					? String(localized: "evox_recent_missed")
					: (log.isOutgoing ? String(localized: "evox_recent_made") : String(localized: "evox_recent_received")),
				service: EvoxAccountLabels.service(for: log.callLog.localAddress),
				timeLabel: EvoxFormat.callTime(log.startDate),
				missed: log.isMissed,
				outgoing: log.isOutgoing
			)
		}
	}

	var body: some View {
		ZStack {
			EvoxScreenBackground()

			ScrollView {
				VStack(alignment: .leading, spacing: 0) {
					header
						.padding(.top, 8)

					Text("evox_home_title")
						.font(EvoxFont.title(24))
						.foregroundStyle(EvoxColors.text)
						.padding(.top, 20)
						.padding(.bottom, 12)

					if lines.isEmpty {
						Text("evox_home_empty_lines")
							.font(EvoxFont.body(15))
							.foregroundStyle(EvoxColors.textSecondary)
							.padding(.vertical, 12)
					} else {
						LazyVGrid(
							columns: [
								GridItem(.flexible(), spacing: 12),
								GridItem(.flexible(), spacing: 12)
							],
							spacing: 12
						) {
							ForEach(lines.indices, id: \.self) { index in
								EvoxLineCard(line: lines[index]) {
									onOpenDialer(choices.indices.contains(index) ? choices[index] : nil, nil)
								}
							}
						}
					}

					Button(action: onAddLine) {
						HStack(spacing: 6) {
							Image("plus-circle")
								.renderingMode(.template)
								.resizable()
								.foregroundStyle(EvoxColors.accentText)
								.frame(width: 18, height: 18)
							Text("evox_home_add_line")
								.font(EvoxFont.semibold(14))
								.foregroundStyle(EvoxColors.accentText)
						}
						.frame(height: 44)
						.contentShape(Rectangle())
					}
					.buttonStyle(.plain)
					.padding(.top, 6)

					HStack(alignment: .firstTextBaseline) {
						Text("evox_home_recents")
							.font(EvoxFont.section(18))
							.foregroundStyle(EvoxColors.text)
						Spacer()
						Button(action: onSeeAll) {
							Text("evox_home_see_all")
								.font(EvoxFont.semibold(14))
								.foregroundStyle(EvoxColors.accentText)
								.frame(height: 44)
								.contentShape(Rectangle())
						}
						.buttonStyle(.plain)
					}
					.padding(.top, 20)

					if recents.isEmpty {
						Text("evox_home_empty_recents")
							.font(EvoxFont.body(15))
							.foregroundStyle(EvoxColors.textTertiary)
							.padding(.vertical, 16)
					} else {
						VStack(spacing: 0) {
							ForEach(recents.indices, id: \.self) { index in
								let row = recents[index]
								if index > 0 {
									Divider()
										.background(EvoxColors.borderSubtle)
										.padding(.leading, 66)
								}
								EvoxRecentRow(row: row) {
									onOpenDialer(nil, row.address)
								}
							}
						}
						.background(
							RoundedRectangle(cornerRadius: 20)
								.fill(EvoxColors.surface)
						)
						.overlay(
							RoundedRectangle(cornerRadius: 20)
								.stroke(EvoxColors.borderSubtle, lineWidth: 1)
						)
						.padding(.top, 10)
					}
				}
				.padding(.horizontal, 20)
				.padding(.bottom, 24)
				.frame(maxWidth: SharedMainViewModel.shared.maxWidth)
				.frame(maxWidth: .infinity)
			}
		}
	}

	private var header: some View {
		HStack {
			Image("evox-logo-horizontal")
				.resizable()
				.scaledToFit()
				.frame(width: 96, height: 30)
				.accessibilityLabel(Text(verbatim: Bundle.main.displayName))
			Spacer()
			Button(action: onOpenSettings) {
				Image("list")
					.renderingMode(.template)
					.resizable()
					.foregroundStyle(EvoxColors.text)
					.frame(width: 20, height: 20)
					.frame(width: 44, height: 44)
					.background(Circle().fill(EvoxColors.surfaceAlt))
					.overlay(Circle().stroke(EvoxColors.border, lineWidth: 1))
					.contentShape(Circle())
			}
			.buttonStyle(.plain)
			.accessibilityLabel(Text("evox_nav_settings"))
		}
	}
}
