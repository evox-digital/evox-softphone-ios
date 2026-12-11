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

// FORK: EVOX contacts list and detail (upstream list/edition flows, EVOX tokens).
struct EvoxContactsView: View {
	@ObservedObject private var contactsManager = ContactsManager.shared
	@ObservedObject private var magicSearch = MagicSearchSingleton.shared
	@StateObject private var contactsListViewModel = ContactsListViewModel()

	var onOpenDialer: (_ number: String) -> Void = { _ in }

	@State private var search = ""
	@State private var selected: ContactAvatarModel?
	@State private var editingContact: ContactAvatarModel?
	@State private var showEdit = false
	@State private var showDismissPopup = false

	var body: some View {
		ZStack {
			EvoxScreenBackground()

			VStack(alignment: .leading, spacing: 0) {
				Text("evox_nav_contacts")
					.font(EvoxFont.title(24))
					.foregroundStyle(EvoxColors.text)
					.padding(.horizontal, 20)
					.padding(.top, 12)

				HStack(spacing: 8) {
					Image("magnifying-glass")
						.renderingMode(.template)
						.resizable()
						.foregroundStyle(EvoxColors.textTertiary)
						.frame(width: 18, height: 18)
					TextField("history_call_start_search_bar_filter_hint", text: $search)
						.font(EvoxFont.body(15))
						.foregroundStyle(EvoxColors.text)
						.disableAutocorrection(true)
						.autocapitalization(.none)
					if !search.isEmpty {
						Button {
							search = ""
						} label: {
							Image("x")
								.renderingMode(.template)
								.resizable()
								.foregroundStyle(EvoxColors.textTertiary)
								.frame(width: 16, height: 16)
								.frame(width: 32, height: 32)
						}
						.buttonStyle(.plain)
					}
				}
				.padding(.horizontal, 12)
				.frame(height: 44)
				.background(RoundedRectangle(cornerRadius: 22).fill(EvoxColors.surfaceMuted))
				.padding(.horizontal, 20)
				.padding(.top, 12)

				if contactsManager.avatarListModel.isEmpty {
					Text("contacts_list_empty")
						.font(EvoxFont.body(15))
						.foregroundStyle(EvoxColors.textSecondary)
						.padding(.horizontal, 20)
						.padding(.top, 24)
					Spacer()
				} else {
					ScrollView {
						LazyVStack(spacing: 0) {
							ForEach(contactsManager.avatarListModel) { contact in
								Button {
									selected = contact
								} label: {
									HStack(spacing: 12) {
										Avatar(contactAvatarModel: contact, avatarSize: 40, hidePresence: true)
										VStack(alignment: .leading, spacing: 2) {
											Text(contact.name)
												.font(EvoxFont.semibold(15))
												.foregroundStyle(EvoxColors.text)
												.lineLimit(1)
											if let address = contact.addresses.first {
												Text(address)
													.font(EvoxFont.caption(12))
													.foregroundStyle(EvoxColors.textTertiary)
													.lineLimit(1)
											}
										}
										Spacer(minLength: 8)
										Image("caret-right")
											.renderingMode(.template)
											.resizable()
											.foregroundStyle(EvoxColors.textTertiary)
											.frame(width: 16, height: 16)
									}
									.padding(.horizontal, 20)
									.padding(.vertical, 10)
									.contentShape(Rectangle())
								}
								.buttonStyle(.plain)
								.accessibilityElement(children: .combine)
							}
						}
						.padding(.top, 8)
						.padding(.bottom, 24)
					}
				}
			}
		}
		.onChange(of: search) { value in
			magicSearch.currentFilter = value
			magicSearch.searchForContacts()
		}
		.sheet(item: $selected) { contact in
			EvoxContactDetail(
				contact: contact,
				onCall: { address in
					selected = nil
					onOpenDialer(address)
				},
				onEdit: {
					editingContact = contact
					selected = nil
					showEdit = true
				}
			)
		}
		.sheet(isPresented: $showEdit) {
			EditContactFragment(
				contactAvatarModel: editingContact,
				isShowEditContactFragment: $showEdit,
				isShowDismissPopup: $showDismissPopup
			)
			.environmentObject(contactsListViewModel)
		}
	}
}

struct EvoxContactDetail: View {
	@Environment(\.dismiss) private var dismiss
	@ObservedObject var contact: ContactAvatarModel
	var onCall: (String) -> Void = { _ in }
	var onEdit: () -> Void = {}

	var body: some View {
		ZStack {
			EvoxColors.background.ignoresSafeArea()
			ScrollView {
				VStack(spacing: 16) {
					HStack {
						EvoxBackButton { dismiss() }
						Spacer()
						Button(action: onEdit) {
							Image("user-circle-gear")
								.renderingMode(.template)
								.resizable()
								.foregroundStyle(EvoxColors.accentText)
								.frame(width: 24, height: 24)
								.frame(width: 44, height: 44)
						}
						.buttonStyle(.plain)
						.accessibilityLabel(Text("contact_details_edit"))
					}
					.padding(.horizontal, 12)
					.padding(.top, 8)

					Avatar(contactAvatarModel: contact, avatarSize: 96, hidePresence: true)
					Text(contact.name)
						.font(EvoxFont.title(24))
						.foregroundStyle(EvoxColors.text)
						.multilineTextAlignment(.center)

					VStack(spacing: 0) {
						ForEach(contact.addresses.indices, id: \.self) { index in
							let address = contact.addresses[index]
							if index > 0 {
								Divider().background(EvoxColors.borderSubtle)
							}
							Button {
								onCall(address)
							} label: {
								HStack(spacing: 12) {
									Image("phone")
										.renderingMode(.template)
										.resizable()
										.foregroundStyle(EvoxColors.accentText)
										.frame(width: 20, height: 20)
									Text(address)
										.font(EvoxFont.body(15))
										.foregroundStyle(EvoxColors.text)
										.lineLimit(1)
									Spacer()
								}
								.padding(.horizontal, 16)
								.padding(.vertical, 14)
								.contentShape(Rectangle())
							}
							.buttonStyle(.plain)
						}

						ForEach(contact.phoneNumbersWithLabel.indices, id: \.self) { index in
							let phone = contact.phoneNumbersWithLabel[index]
							if index > 0 || !contact.addresses.isEmpty {
								Divider().background(EvoxColors.borderSubtle)
							}
							Button {
								onCall(phone.phoneNumber)
							} label: {
								HStack(spacing: 12) {
									Image("phone")
										.renderingMode(.template)
										.resizable()
										.foregroundStyle(EvoxColors.accentText)
										.frame(width: 20, height: 20)
									VStack(alignment: .leading, spacing: 2) {
										Text(phone.phoneNumber)
											.font(EvoxFont.body(15))
											.foregroundStyle(EvoxColors.text)
										if !phone.label.isEmpty {
											Text(phone.label)
												.font(EvoxFont.caption(12))
												.foregroundStyle(EvoxColors.textTertiary)
										}
									}
									Spacer()
								}
								.padding(.horizontal, 16)
								.padding(.vertical, 14)
								.contentShape(Rectangle())
							}
							.buttonStyle(.plain)
						}
					}
					.background(RoundedRectangle(cornerRadius: 18).fill(EvoxColors.surface))
					.overlay(RoundedRectangle(cornerRadius: 18).stroke(EvoxColors.borderSubtle, lineWidth: 1))
					.padding(.horizontal, 20)
				}
				.padding(.bottom, 24)
			}
		}
	}
}
