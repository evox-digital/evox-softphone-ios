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

// FORK: EVOX main shell (Home + bottom bar Home / keypad / Contacts, PRD section 7.1).
struct EvoxMainView: View {
	@ObservedObject private var coreContext = CoreContext.shared
	@ObservedObject private var telecomManager = TelecomManager.shared
	@ObservedObject private var appearanceStore = EvoxAppearanceStore.shared

	@StateObject private var callViewModel = CallViewModel()
	@StateObject private var historyViewModel = HistoryListViewModel()

	@State private var selectedTab = 0
	@State private var showSettings = false
	@State private var showDialer = false
	@State private var dialerChoice: EvoxAccountChoice?
	@State private var dialerNumber = ""
	@State private var showHistory = false
	@State private var showAssistant = false
	@State private var showAdvancedSettings = false
	@State private var demoCallVisible = false
	@State private var demo = EvoxDemo.data
	@State private var demoApplied = false

	private var showCallScreen: Bool {
		if demoCallVisible {
			return true
		}
		return telecomManager.callInProgress
			&& telecomManager.callDisplayed
			&& (telecomManager.callStarted || telecomManager.outgoingCallStarted)
	}

	private var showCallBanner: Bool {
		telecomManager.callInProgress
			&& !telecomManager.callDisplayed
			&& (telecomManager.callStarted || telecomManager.outgoingCallStarted)
	}

	private var choices: [EvoxAccountChoice] {
		if let demo = demo {
			return demo.choices
		}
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

	var body: some View {
		ZStack(alignment: .bottom) {
			EvoxColors.background.ignoresSafeArea()

			VStack(spacing: 0) {
				if showCallBanner {
					callBanner
				}

				Group {
					if selectedTab == 0 {
						EvoxHomeView(
							historyViewModel: historyViewModel,
							onOpenSettings: { showSettings = true },
							onAddLine: { showAssistant = true },
							onOpenDialer: { choice, number in
								dialerChoice = choice
								dialerNumber = number ?? ""
								showDialer = true
							},
							onSeeAll: { showHistory = true },
							demo: demo
						)
					} else {
						EvoxContactsView(onOpenDialer: { number in
							dialerChoice = nil
							dialerNumber = number
							showDialer = true
						})
					}
				}
				.frame(maxWidth: .infinity, maxHeight: .infinity)

				bottomBar
			}

			if showCallScreen {
				EvoxCallView(
					callViewModel: callViewModel,
					onMinimize: {
						if demoCallVisible {
							demoCallVisible = false
						} else {
							telecomManager.callDisplayed = false
						}
					},
					demo: demoCallVisible ? demo?.call : nil
				)
				.transition(.move(edge: .bottom))
			}
		}
		.sheet(isPresented: $showDialer) {
			EvoxDialerView(
				choices: choices,
				initialChoice: dialerChoice,
				initialNumber: dialerNumber,
				onCall: { choice, number in
					if demo == nil {
						startCall(choice: choice, number: number)
					}
				}
			)
		}
		.fullScreenCover(isPresented: $showSettings) {
			EvoxSettingsView(
				demo: demo,
				onClose: { showSettings = false },
				onAddLine: {
					showSettings = false
					showAssistant = true
				},
				onOpenAdvanced: {
					showSettings = false
					showAdvancedSettings = true
				}
			)
		}
		.fullScreenCover(isPresented: $showHistory) {
			EvoxHistoryView(
				viewModel: historyViewModel,
				onClose: { showHistory = false },
				onOpenDialer: { number in
					showHistory = false
					dialerChoice = nil
					dialerNumber = number
					showDialer = true
				}
			)
		}
		.fullScreenCover(isPresented: $showAssistant) {
			EvoxAssistantView(isShowBack: true, onBackPressed: { showAssistant = false })
				// FORK: the EVOX onboarding reference is light; keep it readable when the app theme is dark.
				.preferredColorScheme(.light)
		}
		.fullScreenCover(isPresented: $showAdvancedSettings) {
			SettingsFragment(isShowSettingsFragment: $showAdvancedSettings)
		}
		.onAppear {
			applyDemoIfNeeded()
		}
	}

	private var callBanner: some View {
		Button {
			telecomManager.callDisplayed = true
		} label: {
			HStack(spacing: 10) {
				Image("phone")
					.renderingMode(.template)
					.resizable()
					.foregroundStyle(Color.white)
					.frame(width: 20, height: 20)
				Text(callViewModel.displayName.isEmpty ? String(localized: "evox_call_incoming") : callViewModel.displayName)
					.font(EvoxFont.semibold(15))
					.foregroundStyle(Color.white)
					.lineLimit(1)
				Spacer()
				Text(callViewModel.isPaused || telecomManager.isPausedByRemote
					? String(localized: "call_state_paused")
					: String(localized: "call_state_connected"))
					.font(EvoxFont.body(13))
					.foregroundStyle(Color.white)
			}
			.padding(.horizontal, 16)
			.frame(height: 44)
			.frame(maxWidth: .infinity)
			.background(EvoxColors.callGreen)
		}
		.buttonStyle(.plain)
	}

	private var bottomBar: some View {
		ZStack(alignment: .top) {
			HStack(spacing: 0) {
				tabButton(index: 0, systemImage: "house.fill", label: "evox_nav_home")
				Spacer().frame(width: 80)
				tabButton(index: 1, systemImage: "person.2.fill", label: "evox_nav_contacts")
			}
			.padding(.top, 10)
			.frame(height: 84)
			.frame(maxWidth: .infinity)
			.background(EvoxColors.navBackground)
			.overlay(
				Rectangle()
					.fill(EvoxColors.navBorder)
					.frame(height: 1)
					.frame(maxHeight: .infinity, alignment: .top)
			)

			Button {
				dialerChoice = nil
				dialerNumber = ""
				showDialer = true
			} label: {
				Image(systemName: "circle.grid.3x3.fill")
					.renderingMode(.template)
					.resizable()
					.foregroundStyle(EvoxColors.onAccent)
					.frame(width: 26, height: 26)
					.frame(width: 64, height: 64)
					.background(Circle().fill(EvoxColors.accent))
					.overlay(
						Circle()
							.stroke(EvoxColors.navBackground, lineWidth: 6)
					)
					.contentShape(Circle())
			}
			.buttonStyle(.plain)
			.offset(y: -28)
			.accessibilityLabel(Text("evox_nav_dialer"))
		}
	}

	private func tabButton(index: Int, systemImage: String, label: LocalizedStringKey) -> some View {
		Button {
			selectedTab = index
		} label: {
			VStack(spacing: 4) {
				Image(systemName: systemImage)
					.renderingMode(.template)
					.resizable()
					.foregroundStyle(selectedTab == index ? EvoxColors.accentText : EvoxColors.navInactive)
					.frame(width: 22, height: 22)
				Text(label)
					.font(EvoxFont.semibold(11))
					.foregroundStyle(selectedTab == index ? EvoxColors.accentText : EvoxColors.navInactive)
			}
			.frame(maxWidth: .infinity)
			.frame(height: 64)
			.contentShape(Rectangle())
		}
		.buttonStyle(.plain)
		.accessibilityAddTraits(selectedTab == index ? .isSelected : [])
	}

	private func startCall(choice: EvoxAccountChoice?, number: String) {
		guard let address = try? Factory.Instance.createAddress(addr: number) else {
			Log.warn("EVOX: unable to create address for [\(number)]")
			return
		}
		// FORK: EVOX "Call with" - the selected account is used for this call only.
		TelecomManager.shared.nextCallAccount = choice?.account
		TelecomManager.shared.doCallOrJoinConf(address: address)
	}

	private func applyDemoIfNeeded() {
		guard let demo = demo, !demoApplied else { return }
		demoApplied = true
		appearanceStore.appearance = demo.appearance
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
			if demo.call != nil {
				demoCallVisible = demo.screen == "call"
			}
			switch demo.screen {
			case "dialer":
				showDialer = true
			case "settings", "appearance":
				showSettings = true
			case "contacts":
				selectedTab = 1
			case "history":
				showHistory = true
			case "assistant":
				showAssistant = true
			default:
				break
			}
		}
	}
}

// MARK: - Debug-only demo state for screenshots

struct EvoxDemoCall {
	let name: String
	let number: String
	let service: String
	let user: String
	let duration: Int
}

struct EvoxDemoData {
	let lines: [EvoxLineData]
	let choices: [EvoxAccountChoice]
	let recents: [EvoxRecentRowData]
	let call: EvoxDemoCall?
	let screen: String
	let appearance: EvoxAppearance
}

enum EvoxDemo {
	static var isEnabled: Bool { data != nil }

	static var data: EvoxDemoData? {
#if DEBUG
		let environment = ProcessInfo.processInfo.environment
		guard environment["EVOX_DEMO_UI"] == "1" else { return nil }
		let appearance = EvoxAppearance(rawValue: environment["EVOX_DEMO_THEME"] ?? "dark") ?? .dark
		let line = EvoxLineData(
			id: "line",
			service: String(localized: "evox_home_service_line"),
			user: "4733001234",
			isDefault: true,
			status: .connected
		)
		let pabx = EvoxLineData(
			id: "pabx",
			service: String(localized: "evox_home_service_pabx"),
			user: "Ramal 2031",
			isDefault: false,
			status: .connected
		)
		let choices = [
			EvoxAccountChoice(
				id: "line",
				service: String(localized: "evox_home_service_line"),
				user: "4733001234",
				isDefault: true,
				account: nil
			),
			EvoxAccountChoice(
				id: "pabx",
				service: String(localized: "evox_home_service_pabx"),
				user: "Ramal 2031",
				isDefault: false,
				account: nil
			)
		]
		let recents = [
			EvoxRecentRowData(
				title: "Maria Souza",
				address: "4733001234",
				typeLabel: String(localized: "evox_recent_made"),
				service: String(localized: "evox_home_service_line"),
				timeLabel: "14:32",
				missed: false,
				outgoing: true
			),
			EvoxRecentRowData(
				title: "(47) 99812-4410",
				address: "47998124410",
				typeLabel: String(localized: "evox_recent_missed"),
				service: String(localized: "evox_home_service_pabx"),
				timeLabel: "13:05",
				missed: true,
				outgoing: false
			),
			EvoxRecentRowData(
				title: "Recepção - ramal 2000",
				address: "2000",
				typeLabel: String(localized: "evox_recent_received"),
				service: String(localized: "evox_home_service_pabx"),
				timeLabel: "11:48",
				missed: false,
				outgoing: false
			),
			EvoxRecentRowData(
				title: "Suporte EVOX",
				address: "4733009999",
				typeLabel: String(localized: "evox_recent_made"),
				service: String(localized: "evox_home_service_line"),
				timeLabel: "09:20",
				missed: false,
				outgoing: true
			)
		]
		let call = EvoxDemoCall(
			name: "Maria Souza",
			number: "(47) 3300-1234",
			service: String(localized: "evox_home_service_line"),
			user: "4733001234",
			duration: 135
		)
		return EvoxDemoData(
			lines: [line, pabx],
			choices: choices,
			recents: recents,
			call: call,
			screen: environment["EVOX_DEMO_SCREEN"] ?? "home",
			appearance: appearance
		)
#else
		return nil
#endif
	}
}
