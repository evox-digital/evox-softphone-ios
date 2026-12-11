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

// FORK: EVOX call history list (reuses HistoryListViewModel with EVOX tokens).
struct EvoxHistoryView: View {
	@ObservedObject var viewModel: HistoryListViewModel

	var onClose: () -> Void = {}
	var onOpenDialer: (_ number: String) -> Void = { _ in }

	@State private var missedOnly = false
	@State private var showDeleteAll = false

	var body: some View {
		ZStack {
			EvoxScreenBackground()

			VStack(alignment: .leading, spacing: 0) {
				HStack(spacing: 4) {
					EvoxBackButton(action: onClose)
						.padding(.leading, -10)
					Text("history_title")
						.font(EvoxFont.title(22))
						.foregroundStyle(EvoxColors.text)
						.lineLimit(1)
					Spacer()
					Button {
						showDeleteAll = true
					} label: {
						Image("trash-simple")
							.renderingMode(.template)
							.resizable()
							.foregroundStyle(EvoxColors.textSecondary)
							.frame(width: 20, height: 20)
							.frame(width: 44, height: 44)
							.contentShape(Rectangle())
					}
					.buttonStyle(.plain)
					.accessibilityLabel(Text("history_dialog_delete_all_call_logs_title"))
				}
				.padding(.horizontal, 20)
				.padding(.top, 8)

				HStack(spacing: 8) {
					filterPill(
						title: Text("history_list_filter_all"),
						selected: !missedOnly
					) {
						missedOnly = false
						viewModel.setMissedCallsOnly(false)
					}
					filterPill(
						title: Text("history_list_filter_missed"),
						selected: missedOnly
					) {
						missedOnly = true
						viewModel.setMissedCallsOnly(true)
					}
					Spacer()
				}
				.padding(.horizontal, 20)
				.padding(.top, 12)

				if viewModel.callLogs.isEmpty {
					Text("history_list_empty_history")
						.font(EvoxFont.body(15))
						.foregroundStyle(EvoxColors.textSecondary)
						.padding(.horizontal, 20)
						.padding(.top, 24)
					Spacer()
				} else {
					ScrollView {
						LazyVStack(spacing: 0) {
							ForEach(viewModel.callLogs) { log in
								EvoxRecentRow(row: row(log)) {
									onOpenDialer(log.address)
								}
								.contextMenu {
									Button(role: .destructive) {
										viewModel.removeCallLog(historyModel: log)
									} label: {
										Text("history_dialog_delete_all_call_logs_title")
									}
								}
								if log.id != viewModel.callLogs.last?.id {
									Divider()
										.background(EvoxColors.borderSubtle)
										.padding(.leading, 66)
								}
							}
						}
						.padding(.top, 8)
						.padding(.bottom, 24)
					}
				}
			}
		}
		.onAppear {
			viewModel.setMissedCallsOnly(missedOnly)
		}
		.alert(isPresented: $showDeleteAll) {
			Alert(
				title: Text("history_dialog_delete_all_call_logs_title"),
				message: Text("history_dialog_delete_all_call_logs_message"),
				primaryButton: .destructive(Text("dialog_confirm")) {
					viewModel.removeCallLogs()
				},
				secondaryButton: .cancel(Text("dialog_cancel"))
			)
		}
	}

	private func filterPill(title: Text, selected: Bool, action: @escaping () -> Void) -> some View {
		Button(action: action) {
			title
				.font(EvoxFont.semibold(13))
				.foregroundStyle(selected ? EvoxColors.onAccent : EvoxColors.text)
				.padding(.horizontal, 14)
				.frame(height: 36)
				.background(Capsule().fill(selected ? EvoxColors.accent : EvoxColors.surfaceMuted))
		}
		.buttonStyle(.plain)
		.accessibilityAddTraits(selected ? .isSelected : [])
	}

	private func row(_ log: HistoryModel) -> EvoxRecentRowData {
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
