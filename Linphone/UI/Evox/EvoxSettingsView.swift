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

// FORK: EVOX settings, appearance picker and lines management (PRD section 7.1).
struct EvoxSettingsView: View {
	@ObservedObject private var coreContext = CoreContext.shared
	@ObservedObject private var appearanceStore = EvoxAppearanceStore.shared
	@StateObject private var accountProfileViewModel = AccountProfileViewModel()

	var demo: EvoxDemoData?
	var onClose: () -> Void = {}
	var onAddLine: () -> Void = {}
	var onOpenAdvanced: () -> Void = {}

	@State private var showLines = false
	@State private var showAbout = false
	@State private var showAccountProfile = false
	@State private var accountIndex = 0

	private var accounts: [AccountModel] {
		coreContext.accounts
	}

	var body: some View {
		ZStack {
			EvoxScreenBackground()

			ScrollView {
				VStack(alignment: .leading, spacing: 0) {
					HStack(spacing: 4) {
						EvoxBackButton(action: onClose)
							.padding(.leading, -10)
						Text("evox_settings_title")
							.font(EvoxFont.title(22))
							.foregroundStyle(EvoxColors.text)
						Spacer()
					}
					.padding(.top, 8)

					EvoxSectionLabel(key: "evox_appearance_title")
						.padding(.top, 24)
						.padding(.bottom, 4)

					Text("evox_appearance_description")
						.font(EvoxFont.body(14))
						.foregroundStyle(EvoxColors.textSecondary)
						.padding(.bottom, 14)

					HStack(spacing: 12) {
						EvoxAppearanceCard(
							appearance: .dark,
							selected: appearanceStore.appearance == .dark
						) {
							applyAppearance(.dark)
						}
						EvoxAppearanceCard(
							appearance: .light,
							selected: appearanceStore.appearance == .light
						) {
							applyAppearance(.light)
						}
					}

					EvoxSectionLabel(key: "evox_settings_general")
						.padding(.top, 28)
						.padding(.bottom, 8)

					VStack(spacing: 0) {
						EvoxSettingsRowButton(
							icon: "phone",
							title: "evox_settings_lines",
							summary: linesSummary,
							onTap: { showLines = true }
						)
						Divider().background(EvoxColors.borderSubtle).padding(.leading, 48)
						EvoxSettingsRowButton(
							icon: "bell",
							title: "evox_settings_notifications",
							summary: String(localized: "evox_settings_notifications_summary"),
							onTap: onOpenAdvanced
						)
						Divider().background(EvoxColors.borderSubtle).padding(.leading, 48)
						EvoxSettingsRowButton(
							icon: "speaker-high",
							title: "evox_settings_audio",
							summary: String(localized: "evox_settings_audio_summary"),
							onTap: onOpenAdvanced
						)
						Divider().background(EvoxColors.borderSubtle).padding(.leading, 48)
						EvoxSettingsRowButton(
							icon: "gear",
							title: "evox_settings_upstream",
							summary: String(localized: "evox_settings_upstream_summary"),
							onTap: onOpenAdvanced
						)
						Divider().background(EvoxColors.borderSubtle).padding(.leading, 48)
						EvoxSettingsRowButton(
							icon: "info",
							title: "evox_settings_about",
							summary: aboutSummary,
							onTap: { showAbout = true }
						)
					}
					.background(RoundedRectangle(cornerRadius: 18).fill(EvoxColors.surface))
					.overlay(RoundedRectangle(cornerRadius: 18).stroke(EvoxColors.borderSubtle, lineWidth: 1))
				}
				.padding(.horizontal, 20)
				.padding(.bottom, 24)
				.frame(maxWidth: SharedMainViewModel.shared.maxWidth)
				.frame(maxWidth: .infinity)
			}
		}
		.sheet(isPresented: $showAbout) {
			EvoxAboutView()
		}
		.fullScreenCover(isPresented: $showLines) {
			EvoxLinesView(
				accounts: accounts,
				demo: demo,
				onClose: { showLines = false },
				onAddLine: {
					showLines = false
					onAddLine()
				},
				onOpenAccount: { index in
					accountIndex = index
					accountProfileViewModel.accountModelIndex = index
					accountProfileViewModel.setAvatarModel()
					showLines = false
					showAccountProfile = true
				}
			)
		}
		.fullScreenCover(isPresented: $showAccountProfile) {
			AccountProfileFragment(isShowAccountProfileFragment: $showAccountProfile)
				.environmentObject(accountProfileViewModel)
		}
		.preferredColorScheme(appearanceStore.appearance.colorScheme)
	}

	private var linesSummary: String {
		let services = accounts.map { EvoxAccountLabels.service($0) }
		return services.isEmpty ? String(localized: "evox_home_empty_lines") : services.joined(separator: ", ")
	}

	private var aboutSummary: String {
		String(format: String(localized: "evox_settings_about_summary"), appVersion())
	}

	private func appVersion() -> String {
		Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
	}

	private func applyAppearance(_ appearance: EvoxAppearance) {
		withAnimation {
			appearanceStore.appearance = appearance
		}
	}
}

struct EvoxAppearanceCard: View {
	let appearance: EvoxAppearance
	let selected: Bool
	let onTap: () -> Void

	var body: some View {
		Button(action: onTap) {
			VStack(alignment: .leading, spacing: 10) {
				preview
					.frame(height: 150)
					.clipShape(RoundedRectangle(cornerRadius: 12))
					.overlay(
						RoundedRectangle(cornerRadius: 12)
							.stroke(EvoxColors.border, lineWidth: 1)
					)

				HStack(spacing: 8) {
					ZStack {
						Circle()
							.fill(selected ? EvoxColors.ringsSecondary : Color.clear)
							.frame(width: 20, height: 20)
						Circle()
							.stroke(EvoxColors.textTertiary, lineWidth: 2)
							.frame(width: 20, height: 20)
							.opacity(selected ? 0 : 1)
						if selected {
							Image("check")
								.renderingMode(.template)
								.resizable()
								.foregroundStyle(Color.white)
								.frame(width: 12, height: 12)
						}
					}
					Text(appearance.titleKey)
						.font(EvoxFont.semibold(15))
						.foregroundStyle(EvoxColors.text)
				}

				Text(appearance.summaryKey)
					.font(EvoxFont.caption(12))
					.foregroundStyle(EvoxColors.textTertiary)
			}
			.padding(10)
			.background(
				RoundedRectangle(cornerRadius: 18)
					.fill(selected ? EvoxColors.surfaceAlt : EvoxColors.surface)
			)
			.overlay(
				RoundedRectangle(cornerRadius: 18)
					.stroke(selected ? EvoxColors.ringsSecondary : EvoxColors.border, lineWidth: 2)
			)
		}
		.buttonStyle(.plain)
		.accessibilityElement(children: .combine)
		.accessibilityAddTraits(selected ? .isSelected : [])
	}

	private var preview: some View {
		let previewBackground = appearance == .dark ? Color(hex: "#14060E") : Color(hex: "#F7F2F5")
		let previewSurface = appearance == .dark ? Color(hex: "#24101C") : Color.white
		let previewLine = appearance == .dark ? Color(hex: "#2E0F22") : Color.white
		return VStack(alignment: .leading, spacing: 8) {
			RoundedRectangle(cornerRadius: 4)
				.fill(appearance == .dark ? Color(hex: "#4A2539") : Color(hex: "#DCCFD7"))
				.frame(width: 60, height: 8)
			HStack(spacing: 6) {
				RoundedRectangle(cornerRadius: 8)
					.fill(EvoxColors.accent)
					.frame(height: 46)
				RoundedRectangle(cornerRadius: 8)
					.fill(previewSurface)
					.overlay(
						RoundedRectangle(cornerRadius: 8)
							.stroke(appearance == .dark ? Color(hex: "#3F1C31") : Color(hex: "#EADFE6"), lineWidth: 1)
					)
					.frame(height: 46)
			}
			RoundedRectangle(cornerRadius: 4)
				.fill(previewLine)
				.frame(height: 8)
			RoundedRectangle(cornerRadius: 4)
				.fill(previewLine)
				.frame(width: 80, height: 8)
			Spacer(minLength: 0)
			HStack {
				Spacer()
				Circle()
					.fill(EvoxColors.accent)
					.frame(width: 22, height: 22)
				Spacer()
			}
		}
		.padding(12)
		.frame(maxWidth: .infinity, alignment: .leading)
		.background(previewBackground)
	}
}

struct EvoxLinesView: View {
	let accounts: [AccountModel]
	var demo: EvoxDemoData?
	var onClose: () -> Void = {}
	var onAddLine: () -> Void = {}
	var onOpenAccount: (Int) -> Void = { _ in }

	var body: some View {
		ZStack {
			EvoxScreenBackground()

			ScrollView {
				VStack(alignment: .leading, spacing: 0) {
					HStack(spacing: 4) {
						EvoxBackButton(action: onClose)
							.padding(.leading, -10)
						Text("evox_settings_lines")
							.font(EvoxFont.title(22))
							.foregroundStyle(EvoxColors.text)
						Spacer()
					}
					.padding(.top, 8)

					if accounts.isEmpty {
						Text("evox_home_empty_lines")
							.font(EvoxFont.body(15))
							.foregroundStyle(EvoxColors.textSecondary)
							.padding(.top, 20)
					} else {
						VStack(spacing: 0) {
							ForEach(accounts.indices, id: \.self) { index in
								if index > 0 {
									Divider().background(EvoxColors.borderSubtle).padding(.leading, 52)
								}
								accountRow(account: accounts[index], index: index)
							}
						}
						.background(RoundedRectangle(cornerRadius: 18).fill(EvoxColors.surface))
						.overlay(RoundedRectangle(cornerRadius: 18).stroke(EvoxColors.borderSubtle, lineWidth: 1))
						.padding(.top, 20)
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
					.padding(.top, 10)
				}
				.padding(.horizontal, 20)
				.padding(.bottom, 24)
				.frame(maxWidth: SharedMainViewModel.shared.maxWidth)
				.frame(maxWidth: .infinity)
			}
		}
	}

	private func accountRow(account: AccountModel, index: Int) -> some View {
		HStack(spacing: 0) {
			Button(action: { onOpenAccount(index) }) {
				HStack(spacing: 12) {
					Image("phone")
						.renderingMode(.template)
						.resizable()
						.foregroundStyle(EvoxColors.accentText)
						.frame(width: 20, height: 20)
					VStack(alignment: .leading, spacing: 2) {
						Text(EvoxAccountLabels.service(account))
							.font(EvoxFont.medium(15))
							.foregroundStyle(EvoxColors.text)
						Text(account.humanReadableRegistrationState)
							.font(EvoxFont.caption(12))
							.foregroundStyle(account.isRegistrered ? EvoxColors.callGreenText : EvoxColors.textTertiary)
					}
					Spacer(minLength: 8)
					if account.isDefaultAccount {
						Text("evox_home_default_badge")
							.font(EvoxFont.semibold(11))
							.foregroundStyle(EvoxColors.onAccent)
							.padding(.horizontal, 8)
							.padding(.vertical, 3)
							.background(Capsule().fill(EvoxColors.accent))
					}
					Image("caret-right")
						.renderingMode(.template)
						.resizable()
						.foregroundStyle(EvoxColors.textTertiary)
						.frame(width: 18, height: 18)
				}
				.padding(.leading, 16)
				.padding(.vertical, 14)
				.contentShape(Rectangle())
			}
			.buttonStyle(.plain)
			.accessibilityElement(children: .combine)

			if !account.isDefaultAccount {
				Button {
					accounts.forEach { $0.isDefaultAccount = false }
					account.isDefaultAccount = true
					account.setAsDefault()
				} label: {
					Image("check")
						.renderingMode(.template)
						.resizable()
						.foregroundStyle(EvoxColors.textTertiary)
						.frame(width: 18, height: 18)
						.frame(width: 44, height: 44)
						.contentShape(Rectangle())
				}
				.buttonStyle(.plain)
				.accessibilityLabel(Text("evox_home_default_badge"))
			}
		}
		.padding(.trailing, 8)
	}
}

struct EvoxAboutView: View {
	@Environment(\.dismiss) private var dismiss

	var body: some View {
		ZStack {
			EvoxColors.background.ignoresSafeArea()
			VStack(spacing: 16) {
				Image("evox-logo-horizontal")
					.resizable()
					.scaledToFit()
					.frame(height: 40)
					.padding(.top, 24)
				Text("evox_settings_about")
					.font(EvoxFont.section(18))
					.foregroundStyle(EvoxColors.text)
				Text(String(format: String(localized: "evox_about_version"), appVersion()))
					.font(EvoxFont.body(15))
					.foregroundStyle(EvoxColors.textSecondary)
				Text("evox_about_basis")
					.font(EvoxFont.body(15))
					.foregroundStyle(EvoxColors.textSecondary)
				Spacer()
				Button {
					dismiss()
				} label: {
					Text("dialog_close")
				}
				.buttonStyle(EvoxPrimaryButtonStyle(background: EvoxColors.accent, foreground: EvoxColors.onAccent))
				.padding(.bottom, 24)
			}
			.padding(.horizontal, 24)
		}
	}

	private func appVersion() -> String {
		Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
	}
}
