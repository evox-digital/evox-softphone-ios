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

// FORK: single source of EVOX values (services, transport, links and colors).
struct EvoxService: Identifiable {
	let id: String
	let name: String
	let description: String
	let domain: String
	let port: String
	let transport: String

	var server: String {
		port.isEmpty ? domain : "\(domain):\(port)"
	}
}

enum EvoxConfig {
	// Transport confirmed by EVOX on 2026-12-09: UDP 5060 for both services.
	static let line = EvoxService(id: "line", name: "Linha EVOX", description: "Telefone fixo da EVOX",
								  domain: "sip.evox.net.br", port: "5060", transport: "UDP")
	static let pabx = EvoxService(id: "pabx", name: "PABX Empresarial", description: "Ramal da sua empresa",
								  domain: "suite.evox.net.br", port: "5060", transport: "UDP")
	static let services = [line, pabx]

	// Pending EVOX-owned endpoints: empty values keep the feature hidden.
	static let termsUrl = ""
	static let privacyUrl = ""
	static let helpUrl = ""
	static let contactUrl = ""

	static let primary = Color(hex: "#BF1276")
	static let secondary = Color(hex: "#F82862")
	static let intermediate = Color(hex: "#D81868")

	// Disabled primary button: 6.15:1 contrast (#5E5160 on #F3E6EE).
	static let disabledText = Color(hex: "#5E5160")
	static let disabledBackground = Color(hex: "#F3E6EE")

	static var hasHelp: Bool {
		!helpUrl.isEmpty || !termsUrl.isEmpty || !privacyUrl.isEmpty || !contactUrl.isEmpty
	}
}

struct AssistantView: View {
	@ObservedObject private var coreContext = CoreContext.shared

	var body: some View {
		if SharedMainViewModel.shared.displayProfileMode && coreContext.loggedIn {
			ProfileModeFragment()
		} else {
			EvoxAssistantView()
		}
	}
}

struct EvoxAssistantView: View {
	@ObservedObject private var coreContext = CoreContext.shared
	@StateObject private var accountLoginViewModel = AccountLoginViewModel()
	@State private var selectedService: EvoxService?

	var isShowBack: Bool = false
	var onBackPressed: (() -> Void)? = nil

	var body: some View {
		ZStack {
			NavigationView {
				Group {
					if let service = selectedService {
						EvoxLoginView(
							viewModel: accountLoginViewModel,
							service: service,
							onBack: {
								selectedService = nil
								accountLoginViewModel.username = ""
								accountLoginViewModel.passwd = ""
							}
						)
					} else {
						EvoxServiceSelectionView(onSelect: { service in
							accountLoginViewModel.domain = service.server
							accountLoginViewModel.transportType = service.transport
							accountLoginViewModel.accountLabel = service.name
							// FORK: the EVOX login never changes the selected service domain.
							accountLoginViewModel.fixedDomain = true
							selectedService = service
						}, onBack: isShowBack ? onBackPressed : nil)
					}
				}
				.navigationBarHidden(true)
			}
			.navigationViewStyle(StackNavigationViewStyle())

			if coreContext.loggingInProgress {
				PopupLoadingView()
					.background(.black.opacity(0.65))
			}
		}
	}
}

struct EvoxServiceSelectionView: View {
	let onSelect: (EvoxService) -> Void
	var onBack: (() -> Void)? = nil

	var body: some View {
		ScrollView {
			VStack(spacing: 16) {
				if let onBack = onBack {
					HStack {
						Image("caret-left")
							.renderingMode(.template)
							.resizable()
							.foregroundStyle(Color.grayMain2c500)
							.frame(width: 25, height: 25)
							.padding(.all, 10)
							.onTapGesture { onBack() }
						Spacer()
					}
				}

				Image("evox-logo-horizontal")
					.resizable()
					.scaledToFit()
					.frame(height: 56)
					.padding(.top, 40)

				Text("Escolha o serviço")
					.default_text_style_800(styleSize: 24)
					.padding(.top, 16)

				Text("Use os dados da sua linha fornecidos pela EVOX.")
					.default_text_style(styleSize: 15)
					.foregroundStyle(Color.grayMain2c500)
					.multilineTextAlignment(.center)
					.padding(.bottom, 8)

				ForEach(EvoxConfig.services) { service in
					Button(action: { onSelect(service) }) {
						VStack(alignment: .leading, spacing: 6) {
							Text(service.name)
								.default_text_style_700(styleSize: 20)
								.foregroundStyle(Color.orangeMain500)
							Text(service.description)
								.default_text_style(styleSize: 15)
								.foregroundStyle(Color.grayMain2c500)
							Text(service.server)
								.default_text_style(styleSize: 13)
								.foregroundStyle(Color.grayMain2c400)
						}
						.frame(maxWidth: .infinity, alignment: .leading)
						.padding(20)
						.background(Color.grayMain2c100)
						.cornerRadius(20)
					}
				}

				Spacer(minLength: 20)
			}
			.padding(.horizontal, 20)
			.frame(maxWidth: SharedMainViewModel.shared.maxWidth)
		}
		.background(Color(uiColor: .systemBackground))
	}
}

struct EvoxLoginView: View {
	@ObservedObject var viewModel: AccountLoginViewModel
	let service: EvoxService
	let onBack: () -> Void

	@ObservedObject private var coreContext = CoreContext.shared
	@State private var isSecured = true
	@FocusState private var isNameFocused: Bool
	@FocusState private var isPasswordFocused: Bool

	// FORK: EVOX takes a username only; SIP URI separators would change the target server.
	private var isValidUsername: Bool {
		let forbidden = CharacterSet(charactersIn: "@:/").union(.whitespacesAndNewlines)
		return !viewModel.username.isEmpty && viewModel.username.rangeOfCharacter(from: forbidden) == nil
	}

	private var canLogin: Bool {
		isValidUsername && !viewModel.passwd.isEmpty && !coreContext.loggingInProgress
	}

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 10) {
				HStack {
					Image("caret-left")
						.renderingMode(.template)
						.resizable()
						.foregroundStyle(Color.grayMain2c500)
						.frame(width: 25, height: 25)
						.padding(.all, 10)
						.onTapGesture { onBack() }
					Spacer()
				}

				Image("evox-logo-horizontal")
					.resizable()
					.scaledToFit()
					.frame(height: 40)
					.frame(maxWidth: .infinity)
					.padding(.bottom, 8)

				Text("Entrar na sua conta")
					.default_text_style_800(styleSize: 24)

				Text(service.name)
					.default_text_style_700(styleSize: 17)
					.foregroundStyle(Color.orangeMain500)
					.padding(.top, 4)

				Text("Servidor: \(service.server)")
					.default_text_style(styleSize: 13)
					.foregroundStyle(Color.grayMain2c500)
					.padding(.bottom, 8)

				Text("Usuário*")
					.default_text_style_700(styleSize: 15)
					.padding(.bottom, -5)

				TextField("Usuário", text: $viewModel.username)
					.default_text_style(styleSize: 15)
					.disableAutocorrection(true)
					.autocapitalization(.none)
					.frame(height: 25)
					.padding(.horizontal, 20)
					.padding(.vertical, 15)
					.cornerRadius(60)
					.overlay(
						RoundedRectangle(cornerRadius: 60)
							.inset(by: 0.5)
							.stroke(isNameFocused ? Color.orangeMain500 : Color.gray200, lineWidth: 1)
					)
					.focused($isNameFocused)

				Text("Senha*")
					.default_text_style_700(styleSize: 15)
					.padding(.top, 6)
					.padding(.bottom, -5)

				ZStack(alignment: .trailing) {
					Group {
						if isSecured {
							SecureField("Senha", text: $viewModel.passwd)
								.default_text_style(styleSize: 15)
								.frame(height: 25)
								.focused($isPasswordFocused)
						} else {
							TextField("Senha", text: $viewModel.passwd)
								.default_text_style(styleSize: 15)
								.disableAutocorrection(true)
								.autocapitalization(.none)
								.frame(height: 25)
								.focused($isPasswordFocused)
						}
					}

					Button(action: { isSecured.toggle() }) {
						Image(isSecured ? "eye-slash" : "eye")
							.renderingMode(.template)
							.resizable()
							.foregroundStyle(Color.grayMain2c500)
							.frame(width: 20, height: 20)
					}
				}
				.padding(.horizontal, 20)
				.padding(.vertical, 15)
				.cornerRadius(60)
				.overlay(
					RoundedRectangle(cornerRadius: 60)
						.inset(by: 0.5)
						.stroke(isPasswordFocused ? Color.orangeMain500 : Color.gray200, lineWidth: 1)
				)

				Button(action: {
					coreContext.loggingInProgress = true
					viewModel.login()
				}, label: {
					Text("Entrar")
						.default_text_style_white_600(styleSize: 20)
						.foregroundStyle(canLogin ? Color.white : EvoxConfig.disabledText)
						.frame(height: 35)
						.frame(maxWidth: .infinity)
				})
				.padding(.horizontal, 20)
				.padding(.vertical, 10)
				.background(canLogin ? Color.orangeMain500 : EvoxConfig.disabledBackground)
				.cornerRadius(60)
				.disabled(!canLogin)
				.padding(.top, 10)

				Spacer()
			}
			.padding(.horizontal, 20)
			.padding(.top, 10)
			.frame(maxWidth: SharedMainViewModel.shared.maxWidth)
		}
		.background(Color(uiColor: .systemBackground))
		.navigationBarHidden(true)
	}
}

#Preview {
	AssistantView()
}

