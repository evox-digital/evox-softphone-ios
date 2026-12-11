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
import AVFAudio
import linphonesw

// FORK: EVOX in-call screen (PRD section 7.1). All actions reuse CallViewModel/upstream flows.
struct EvoxCallView: View {
	@ObservedObject var callViewModel: CallViewModel
	@ObservedObject private var telecomManager = TelecomManager.shared
	@Environment(\.colorScheme) private var colorScheme

	var onMinimize: () -> Void = {}
	var demo: EvoxDemoCall?

	@StateObject private var startCallViewModel = StartCallViewModel()
	@StateObject private var transferConversations = ConversationsListViewModel()

	@State private var showDtmf = false
	@State private var showAudioRoutes = false
	@State private var showTransfer = false
	@State private var audioRouteOption = 1
	@State private var lineText = ""
	@State private var isSpeaker = false

	private var name: String {
		if let demo = demo { return demo.name }
		return callViewModel.displayName
	}

	private var number: String {
		if let demo = demo { return demo.number }
		return callViewModel.remoteAddressCleanedString
	}

	private var duration: Int {
		if let demo = demo { return demo.duration }
		return callViewModel.timeElapsed
	}

	private var isMuted: Bool {
		demo == nil && callViewModel.micMutted
	}

	private var isHeld: Bool {
		demo == nil && (callViewModel.isPaused || telecomManager.isPausedByRemote)
	}

	private var isHeldByRemote: Bool {
		demo == nil && telecomManager.isPausedByRemote
	}

	var body: some View {
		ZStack {
			EvoxColors.callScreenBackground.ignoresSafeArea()

			if colorScheme == .dark {
				GeometryReader { geometry in
					EvoxRingsBackground(
						diameter: 340,
						offset: CGSize(width: geometry.size.width / 2 + 150, height: 100)
					)
					.position(x: geometry.size.width, y: 0)
				}
				.ignoresSafeArea()
				.opacity(0.7)
			}

			VStack(alignment: .leading, spacing: 0) {
				Button(action: minimize) {
					HStack(spacing: 10) {
						Circle()
							.fill(EvoxColors.callLineDot)
							.frame(width: 10, height: 10)
						Text(lineText.isEmpty ? demoLine : lineText)
							.font(EvoxFont.semibold(13))
							.foregroundStyle(EvoxColors.callLineText)
							.lineLimit(2)
							.multilineTextAlignment(.leading)
					}
					.contentShape(Rectangle())
				}
				.buttonStyle(.plain)
				.accessibilityHint(Text("evox_back"))

				Text(name)
					.font(EvoxFont.title(34))
					.foregroundStyle(EvoxColors.callTitle)
					.lineLimit(2)
					.minimumScaleFactor(0.7)
					.padding(.top, 40)

				Text(number)
					.font(EvoxFont.body(17))
					.foregroundStyle(EvoxColors.callNumber)
					.lineLimit(1)
					.padding(.top, 6)

				Text(EvoxFormat.duration(duration))
					.font(EvoxFont.digits(44))
					.monospacedDigit()
					.foregroundStyle(EvoxColors.callTimer)
					.padding(.top, 14)

				if isHeldByRemote {
					Text("call_state_paused_by_remote")
						.font(EvoxFont.medium(14))
						.foregroundStyle(EvoxColors.callNumber)
						.padding(.top, 6)
				}

				Spacer(minLength: 16)

				controls

				Button(action: hangUp) {
					HStack(spacing: 10) {
						Image("phone-disconnect")
							.renderingMode(.template)
							.resizable()
							.foregroundStyle(EvoxColors.callHangupIcon)
							.frame(width: 26, height: 26)
						Text("evox_call_hangup")
							.font(EvoxFont.semibold(16))
							.foregroundStyle(EvoxColors.callHangupText)
					}
					.frame(maxWidth: .infinity)
					.frame(height: 64)
					.background(RoundedRectangle(cornerRadius: 32).fill(EvoxColors.callHangupBackground))
					.contentShape(RoundedRectangle(cornerRadius: 32))
				}
				.buttonStyle(.plain)
				.padding(.top, 16)
			}
			.padding(.horizontal, 24)
			.padding(.top, 16)
			.padding(.bottom, 16)
			.frame(maxWidth: SharedMainViewModel.shared.maxWidth)
			.frame(maxWidth: .infinity)
		}
		.onAppear {
			updateLine()
			updateAudioRoute()
		}
		.onChange(of: callViewModel.displayName) { _ in
			updateLine()
		}
		.onReceive(callViewModel.timer) { _ in
			if demo == nil {
				callViewModel.timeElapsed = callViewModel.currentCall?.duration ?? 0
				updateAudioRoute()
			}
		}
		.sheet(isPresented: $showDtmf) {
			DialerBottomSheet(
				startCallViewModel: startCallViewModel,
				callViewModel: callViewModel,
				isShowStartCallFragment: .constant(false),
				showingDialer: $showDtmf,
				transferAddress: .constant(nil),
				isShowTransferPopup: .constant(false),
				currentCall: callViewModel.currentCall
			)
		}
		.sheet(isPresented: $showAudioRoutes) {
			AudioRouteBottomSheet(callViewModel: callViewModel, optionsAudioRoute: $audioRouteOption)
				.onDisappear { updateAudioRoute() }
		}
		.fullScreenCover(isPresented: $showTransfer) {
			StartCallFragment(
				showingDialer: $showDtmf,
				isShowStartCallFragment: $showTransfer,
				resetCallView: { callViewModel.resetCallView() }
			)
			.environmentObject(callViewModel)
			.environmentObject(transferConversations)
		}
	}

	private var demoLine: String {
		guard let demo = demo else { return "" }
		return String(format: String(localized: "evox_call_by"), demo.service, demo.user)
	}

	private var controls: some View {
		LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 18) {
			control(icon: isMuted ? "microphone-slash" : "microphone", label: "evox_call_mute", active: isMuted) {
				toggleMute()
			}
			control(icon: "dialer", label: "evox_call_keypad", active: false) {
				showDtmf = true
			}
			control(icon: isSpeaker ? "speaker-high" : "speaker-slash", label: "evox_call_speaker", active: isSpeaker) {
				toggleSpeaker()
			}
			control(icon: "pause", label: "evox_call_hold", active: isHeld) {
				if demo == nil { callViewModel.togglePause() }
			}
			control(icon: "phone-transfer", label: "evox_call_transfer", active: false) {
				startTransfer()
			}
			control(icon: "headset", label: "evox_call_audio", active: false) {
				showAudioRoutes = true
			}
		}
		.padding(.horizontal, 16)
		.padding(.vertical, 22)
		.background(
			RoundedRectangle(cornerRadius: 28)
				.fill(EvoxColors.callPanelBackground)
		)
		.overlay(
			RoundedRectangle(cornerRadius: 28)
				.stroke(EvoxColors.callPanelBorder, lineWidth: 1)
		)
	}

	private func control(
		icon: String,
		label: LocalizedStringKey,
		active: Bool,
		action: @escaping () -> Void
	) -> some View {
		Button(action: action) {
			VStack(spacing: 6) {
				Image(icon)
					.renderingMode(.template)
					.resizable()
					.foregroundStyle(active ? EvoxColors.callControlActiveIcon : EvoxColors.callControlIcon)
					.frame(width: 24, height: 24)
					.frame(width: 58, height: 58)
					.background(
						RoundedRectangle(cornerRadius: 18)
							.fill(active ? EvoxColors.callControlActiveBackground : EvoxColors.callControlBackground)
					)
				Text(label)
					.font(EvoxFont.semibold(12))
					.foregroundStyle(EvoxColors.callControlLabel)
					.lineLimit(1)
			}
			.contentShape(Rectangle())
		}
		.buttonStyle(.plain)
		.accessibilityLabel(Text(label))
		.accessibilityAddTraits(active ? .isSelected : [])
	}

	private func minimize() {
		if demo != nil {
			onMinimize()
		} else {
			telecomManager.callDisplayed = false
		}
	}

	private func hangUp() {
		if demo == nil {
			callViewModel.terminateCall()
		}
	}

	private func toggleMute() {
		if demo == nil {
			callViewModel.toggleMuteMicrophone()
		}
	}

	private func toggleSpeaker() {
		guard demo == nil else { return }
		do {
			try AVAudioSession.sharedInstance().overrideOutputAudioPort(isSpeaker ? .none : .speaker)
		} catch {
			Log.warn("EVOX: unable to change audio route: \(error)")
		}
		updateAudioRoute()
	}

	private func startTransfer() {
		guard demo == nil else { return }
		callViewModel.isTransferInsteadCall = true
		showTransfer = true
	}

	private func updateAudioRoute() {
		let outputs = AVAudioSession.sharedInstance().currentRoute.outputs
		isSpeaker = !outputs.filter { $0.portType.rawValue == "Speaker" }.isEmpty
	}

	private func updateLine() {
		if let demo = demo {
			lineText = String(format: String(localized: "evox_call_by"), demo.service, demo.user)
			return
		}
		CoreContext.shared.doOnCoreQueue { core in
			guard let call = core.currentCall ?? core.calls.first else { return }
			let localAddress = call.callLog?.localAddress
			let service = EvoxAccountLabels.service(for: localAddress)
			let user = EvoxAccountLabels.user(for: localAddress)
			let label = String(format: String(localized: "evox_call_by"), service, user)
			DispatchQueue.main.async {
				lineText = label
			}
		}
	}
}
