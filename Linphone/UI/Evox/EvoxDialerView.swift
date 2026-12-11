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

// FORK: EVOX dialer sheet with "Call with" account selection (PRD section 7.1).
struct EvoxDialerView: View {
	@Environment(\.dismiss) private var dismiss

	let choices: [EvoxAccountChoice]
	var initialChoice: EvoxAccountChoice?
	var initialNumber: String = ""
	var onCall: (EvoxAccountChoice?, String) -> Void = { _, _ in }

	@State private var selectedId: String?
	@State private var number: String = ""

	private let keys: [(digit: String, letters: String)] = [
		("1", ""), ("2", "ABC"), ("3", "DEF"),
		("4", "GHI"), ("5", "JKL"), ("6", "MNO"),
		("7", "PQRS"), ("8", "TUV"), ("9", "WXYZ"),
		("*", ""), ("0", "+"), ("#", "")
	]

	private var selectedChoice: EvoxAccountChoice? {
		choices.first { $0.id == selectedId }
	}

	var body: some View {
		ZStack {
			EvoxColors.sheetBackground.ignoresSafeArea()

			ScrollView {
				VStack(alignment: .leading, spacing: 0) {
					HStack {
						Capsule()
							.fill(EvoxColors.border)
							.frame(width: 44, height: 5)
						Spacer()
						Button {
							dismiss()
						} label: {
							Image("x")
								.renderingMode(.template)
								.resizable()
								.foregroundStyle(EvoxColors.textSecondary)
								.frame(width: 20, height: 20)
								.frame(width: 44, height: 44)
								.contentShape(Rectangle())
						}
						.buttonStyle(.plain)
						.accessibilityLabel(Text("evox_dialer_close"))
					}

					Text("evox_dialer_title")
						.font(EvoxFont.semibold(12))
						.foregroundStyle(EvoxColors.textTertiary)
						.textCase(.uppercase)
						.padding(.top, 12)

					if choices.isEmpty {
						Text("evox_home_empty_lines")
							.font(EvoxFont.body(14))
							.foregroundStyle(EvoxColors.textSecondary)
							.padding(.top, 8)
					} else {
						HStack(spacing: 8) {
							ForEach(choices) { choice in
								Button {
									selectedId = choice.id
								} label: {
									Text(choice.service)
										.font(EvoxFont.semibold(14))
										.foregroundStyle(selectedId == choice.id ? EvoxColors.onAccent : EvoxColors.text)
										.lineLimit(1)
										.padding(.horizontal, 12)
										.frame(height: 44)
										.frame(maxWidth: .infinity)
										.background(
											Capsule().fill(selectedId == choice.id ? EvoxColors.accent : EvoxColors.surfaceMuted)
										)
								}
								.buttonStyle(.plain)
								.accessibilityLabel(Text(choice.service))
								.accessibilityAddTraits(selectedId == choice.id ? .isSelected : [])
							}
						}
						.padding(.top, 8)
					}

					Text(number.isEmpty ? String(localized: "evox_dialer_number_hint") : number)
						.font(EvoxFont.digits(32))
						.foregroundStyle(number.isEmpty ? EvoxColors.textTertiary : EvoxColors.text)
						.lineLimit(1)
						.minimumScaleFactor(0.6)
						.frame(maxWidth: .infinity, alignment: .center)
						.padding(.vertical, 18)
						.accessibilityLabel(Text("evox_dialer_number_hint"))
						.accessibilityValue(Text(number))

					LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
						ForEach(keys, id: \.digit) { key in
							Button {
								number.append(key.digit)
							} label: {
								VStack(spacing: 0) {
									Text(key.digit)
										.font(EvoxFont.digits(26))
										.foregroundStyle(EvoxColors.text)
									Text(key.letters)
										.font(EvoxFont.semibold(10))
										.foregroundStyle(EvoxColors.keypadSecondary)
								}
								.frame(maxWidth: .infinity)
								.frame(height: 60)
								.background(RoundedRectangle(cornerRadius: 18).fill(EvoxColors.keypadBackground))
								.overlay(RoundedRectangle(cornerRadius: 18).stroke(EvoxColors.keypadBorder, lineWidth: 1))
								.contentShape(RoundedRectangle(cornerRadius: 18))
							}
							.buttonStyle(.plain)
							.accessibilityLabel(Text(key.digit))
						}
					}

					HStack(spacing: 10) {
						Button {
							if !number.isEmpty {
								number.removeLast()
							}
						} label: {
							Image("backspace-fill")
								.renderingMode(.template)
								.resizable()
								.foregroundStyle(EvoxColors.text)
								.frame(width: 26, height: 26)
								.frame(maxWidth: .infinity)
								.frame(height: 56)
								.background(RoundedRectangle(cornerRadius: 28).fill(EvoxColors.surfaceMuted))
						}
						.buttonStyle(.plain)
						.accessibilityLabel(Text("evox_dialer_delete"))

						Button {
							guard !number.isEmpty else { return }
							onCall(selectedChoice, number)
							dismiss()
						} label: {
							Image("phone")
								.renderingMode(.template)
								.resizable()
								.foregroundStyle(EvoxColors.onAccent)
								.frame(width: 26, height: 26)
								.frame(maxWidth: .infinity)
								.frame(height: 56)
								.background(RoundedRectangle(cornerRadius: 28).fill(EvoxColors.callGreen))
						}
						.buttonStyle(.plain)
						.disabled(number.isEmpty || choices.isEmpty)
						.opacity(number.isEmpty || choices.isEmpty ? 0.5 : 1)
						.accessibilityLabel(Text("evox_dialer_call"))
					}
					.padding(.top, 14)
					.padding(.bottom, 24)
				}
				.padding(.horizontal, 20)
				.padding(.top, 8)
				.frame(maxWidth: SharedMainViewModel.shared.maxWidth)
				.frame(maxWidth: .infinity)
			}
		}
		.onAppear {
			if selectedId == nil {
				selectedId = initialChoice?.id ?? choices.first(where: { $0.isDefault })?.id ?? choices.first?.id
			}
			if number.isEmpty && !initialNumber.isEmpty {
				number = initialNumber
			}
		}
	}
}
