# FORK.md — EVOX Fone (iOS)

## Projeto-base

- **Nome / repositório:** Linphone for iPhone — `linphone-iphone`, Belledonne Communications
  (<https://gitlab.linphone.org/BC/public/linphone-iphone>)
- **Versão/commit de origem:** tag `6.2.5` — commit `5b33f7318e1d943a226f7f338f77f3376fef7c34`
- **Licença:** GNU GPLv3 (`LICENSE.txt`). Obrigações: manter os avisos de copyright e a licença; ao distribuir o
  software modificado, disponibilizar o código-fonte correspondente sob a mesma licença. O app é distribuído
  publicamente neste repositório e cada versão publicada recebe uma tag.
- **Remote upstream:** `git remote add upstream https://gitlab.linphone.org/BC/public/linphone-iphone.git`
- **Última sincronização:** 2026-12-09 (tag `6.2.5`)

## Versão EVOX → versão Linphone de origem

| Versão EVOX | Linphone de origem |
|---|---|
| 0.1.0 | 6.2.5 |
| 0.2.0 | 6.2.5 |
| 0.2.1 | 6.2.5 |
| 0.3.0 | 6.2.5 |

## Alterações no núcleo (arquivos do projeto-base)

| Arquivo | O que mudou | Motivo | Data | Contribuível ao upstream? |
|---|---|---|---|---|
| `LinphoneApp.xcodeproj/project.pbxproj` | Bundle IDs de app, extensões e testes → `br.net.evox.softphone*`; `CFBundleDisplayName` do app → "EVOX Fone" | Identidade EVOX | 2026-12-09 | Não |
| `LinphoneApp.xcodeproj/project.pbxproj` | `MARKETING_VERSION` `0.1.0`; `CURRENT_PROJECT_VERSION` `1` (o CI sobrescreve com o número da execução) | Versionamento EVOX | 2026-12-09 | Não |
| `LinphoneApp.xcodeproj/project.pbxproj` (fase Crashlytics) | Só executa o Crashlytics se o `GoogleService-Info.plist` tiver `GOOGLE_APP_ID` | Permitir build sem Firebase | 2026-12-09 | Sim (tornar opcional no upstream) |
| `Linphone/Core/CoreContext.swift` | `FirebaseApp.configure()` só roda se o plist tiver `GOOGLE_APP_ID` | Firebase opcional sem a configuração da EVOX | 2026-12-09 | Sim |
| `msgNotificationService/NotificationService.swift` | `FirebaseApp.configure()` só roda se o plist tiver `GOOGLE_APP_ID` | Firebase opcional na extensão de notificações | 2026-12-09 | Sim |
| `Linphone/Info.plist` | `CFBundleURLName` → `br.net.evox.softphone` | Consistência de identidade | 2026-12-09 | Não |
| `Linphone/Linphone.entitlements`, `linphoneExtension/linphoneExtension.entitlements`, `msgNotificationService/msgNotificationService.entitlements` | App Groups → `group.br.net.evox.softphone*`; keychain group → `$(AppIdentifierPrefix)br.net.evox.softphone` | Identidade EVOX | 2026-12-09 | Não |
| `Shared.xcconfig` | `APP_GROUP_NAME` → `group.br.net.evox.softphone.msgNotification` | Identidade EVOX | 2026-12-09 | Não |
| `linphoneExtension/ShareViewController.swift` | App Group do compartilhamento → `group.br.net.evox.softphone.linphoneExtension` | Identidade EVOX | 2026-12-09 | Não |
| `scripts/run-mdm-tests.sh` | Bundle ID e App Groups do teste MDM → `br.net.evox.softphone*` | Consistência de identidade | 2026-12-09 | Não |
| `Linphone/Assets.xcassets/AppIcon.appiconset/1024x1024.png` | Ícone temporário "EVOX" | Identidade visual ainda não definida | 2026-12-09 | Não |
| `GoogleService-Info.plist`, `msgNotificationService/GoogleService-Info.plist` | Removidos do versionamento (configuração Firebase da Belledonne) | Firebase da EVOX não é commitado | 2026-12-09 | Não |
| `.gitignore` | Ignora `GoogleService-Info.plist` | Segurança | 2026-12-09 | Não |
| `README.md` | Seção de identificação do fork no topo e aviso de marcas EVOX | Transparência GPLv3 | 2026-12-09 | Não |
| `Linphone/UI/Assistant/AssistantView.swift` | Assistente EVOX: escolha de serviço, login somente usuário/senha e configuração centralizada | Fase 1 | 2026-12-10 | Não |
| `Linphone/UI/Assistant/Viewmodel/AccountLoginViewModel.swift` | Defaults EVOX, nome "serviço - usuário", conta padrão preservada e sem reset para `sip.linphone.org` | RF-03/RN-03 | 2026-12-10 | Sim (parte) |
| `Linphone/UI/Main/ContentView.swift` | "Adicionar conta" abre o assistente EVOX | Fase 1 | 2026-12-10 | Não |
| `Linphone/Core/CoreContext.swift` | Migração não reabilita URLs de logs/versão da Belledonne | Fase 1 | 2026-12-10 | Não |
| `Linphone/Core/CorePreferences.swift` | Domínio padrão vazio | Fase 1 | 2026-12-10 | Não |
| `Linphone/Ressources/linphonerc-default` | Vídeo, chat, reuniões, STUN, logs e versão desligados; sem domínio Linphone | Fase 1 | 2026-12-10 | Não |
| `Linphone/Ressources/linphonerc-factory` | Sem criação de conta Belledonne | Fase 1 | 2026-12-10 | Não |
| `Linphone/Ressources/assistant_*_default_values` | Defaults do assistente sem serviços da Belledonne | Fase 1 | 2026-12-10 | Não |
| `Linphone/Utils/ThemeManager.swift` | Cor de destaque EVOX `#BF1276` e tom claro | Identidade EVOX | 2026-12-10 | Não |
| `Linphone/UI/Main/Fragments/SideMenu.swift` | Oculta Ajuda enquanto as URLs EVOX não existirem | Fase 1 | 2026-12-10 | Não |
| `Linphone/UI/Main/Settings/Fragments/AccountProfileFragment.swift` | Remove link de exclusão de conta `sip.linphone.org` | Fase 1 | 2026-12-10 | Não |
| `Linphone/UI/Main/Settings/Fragments/SettingsAdvancedFragment.swift` | Oculta provisionamento remoto | Fora de escopo v1 | 2026-12-10 | Não |
| `Linphone/Localizable/en.lproj/Localizable.strings`, `pt-BR.lproj/Localizable.strings` | URLs Belledonne vazias e textos EVOX | RF-13 | 2026-12-10 | Não |
| `Linphone/Localizable/*.lproj/Localizable.strings` | URLs e links da Belledonne esvaziados em todos os idiomas; mensagem de remoção de conta com texto EVOX | RF-13 | 2026-12-10 | Não |
| `Linphone/UI/Assistant/AssistantView.swift` | Estado desabilitado do botão "Entrar" legível (texto `#5E5160` sobre `#F3E6EE`) e correção de caracteres corrompidos | Contraste/acessibilidade | 2026-12-10 | Não |
| `Linphone/UI/Assistant/AssistantView.swift` | Comentário do transporte confirmado (UDP 5060) | Fase 1.1 | 2026-12-10 | Não |
| `Linphone/Info.plist` | Removido o esquema `linphone-config` das URL schemes (provisionamento remoto fora do escopo v1) | Segurança (A-01) | 2026-12-10 | Não |
| `Linphone/Ressources/linphonerc-default`, `linphonerc-factory` | `auto_apply_provisioning_config_uri_handler=0` | Segurança (A-01) | 2026-12-10 | Não |
| `Linphone/UI/Assistant/AssistantView.swift`, `Viewmodel/AccountLoginViewModel.swift` | Domínio fixo do serviço no login EVOX e usuário sem `@`/`:`/`/`/espaços` | Segurança (A-02) | 2026-12-10 | Sim (parte) |
| `Linphone/Core/CoreContext.swift` | Container do App Group (linphonerc e logs) excluído do backup | Segurança (A-03) | 2026-12-10 | Não |
| `Linphone/Fonts/Poppins-*.ttf`, `Inter-*.ttf`, `OFL-*.txt`; `Linphone/Info.plist` (`UIAppFonts`); `LinphoneApp.xcodeproj/project.pbxproj` | Fontes Inter/Poppins (licença OFL) e créditos, registradas no app | Fase 1.2 | 2026-12-10 | Não |
| `Linphone/Localizable/*.lproj/Localizable.strings` | Textos das boas-vindas sem promessa de criptografia | Fase 1.2 (A.3) | 2026-12-10 | Não |
| `.gitignore` | `scripts/test-credentials.env` ignorado | Segurança (M-05) | 2026-12-10 | Não |
| `Linphone/Assets.xcassets/AppIcon.appiconset/1024x1024.png` | Ícone EVOX 1024×1024 sem transparência | RF-12 | 2026-12-10 | Não |
| `Linphone/Assets.xcassets/evox-logo-horizontal.imageset`, `evox-symbol.imageset` | Logotipo e símbolo EVOX | RF-12 | 2026-12-10 | Não |
| `Linphone/Assets.xcassets/illus-belledonne.imageset` | Conteúdo substituído pelo símbolo EVOX (nome do asset mantido) | Remover ilustrações Belledonne | 2026-12-10 | Não |
| `LinphoneApp.xcodeproj/project.pbxproj` | `MARKETING_VERSION` `0.2.0` | Versionamento EVOX | 2026-12-10 | Não |
| `LinphoneApp.xcodeproj/project.pbxproj` | `MARKETING_VERSION` `0.2.1` | Versionamento EVOX | 2026-12-10 | Não |
| `LinphoneApp.xcodeproj/project.pbxproj` | `MARKETING_VERSION` `0.3.0`; arquivos `Linphone/UI/Evox/*.swift` no target | Versionamento EVOX / Fase 1.2 | 2026-12-10 | Não |
| `LinphoneApp.xcodeproj/project.pbxproj` | Removido `INFOPLIST_KEY_UIUserInterfaceStyle = Light` | Tema escuro (RF-14) | 2026-12-10 | Não |
| `Linphone/LinphoneApp.swift` | `EvoxMainView` no lugar do `ContentView` apenas no ponto de entrada; `preferredColorScheme` global; atalho de demonstração só em DEBUG | Fase 1.2 (RF-12/RF-14) | 2026-12-10 | Não |
| `Linphone/TelecomManager/TelecomManager.swift` | `nextCallAccount`: usa a conta escolhida no discador apenas na chamada seguinte (`CallParams.account`) | Discador "Ligar por" (RF-12) | 2026-12-10 | Sim (parte) |

## Extensões próprias (código novo, fora do núcleo)

| Pasta/módulo | Propósito |
|---|---|
| `Linphone/UI/Assistant/AssistantView.swift` (seção `EvoxConfig`/`EvoxAssistantView`) | Configuração centralizada e assistente EVOX |
| `Linphone/UI/Evox/EvoxTheme.swift` | Tokens de cor (claro/escuro), tipografia EVOX e preferência de aparência persistida |
| `Linphone/UI/Evox/EvoxMainView.swift` | Shell EVOX (Início, barra inferior, discador, chamada, configurações) e estado de demonstração só em DEBUG |
| `Linphone/UI/Evox/EvoxComponents.swift` | Componentes reutilizáveis (cartões de linha, recentes, anéis, botões) |
| `Linphone/UI/Evox/EvoxHomeView.swift` | Início "Suas linhas" com linhas e recentes |
| `Linphone/UI/Evox/EvoxDialerView.swift` | Discador em painel com "Ligar por" e teclado |
| `Linphone/UI/Evox/EvoxCallView.swift` | Tela "Em chamada" (reaproveita `CallViewModel`, dialer DTMF e transferência do upstream) |
| `Linphone/UI/Evox/EvoxSettingsView.swift` | Configurações, Aparência, Minhas linhas e Sobre |
| `Linphone/UI/Evox/EvoxContactsView.swift` | Contatos com tokens EVOX (lista e detalhe) |
| `Linphone/UI/Evox/EvoxHistoryView.swift` | Histórico com tokens EVOX |

## Configurações de segurança alteradas em relação ao padrão

- `GoogleService-Info.plist` removido do versionamento; cada build usa a configuração Firebase da EVOX, que não é
  commitada.
- Sem Team ID nem assinatura configurados (conta Apple Developer da EVOX ainda não existe).
- O CI cria um `GoogleService-Info.plist` mínimo apenas para compilar enquanto não há secret com a configuração
  real da EVOX.

## Pendências

- [x] Ícone EVOX aplicado (símbolo "e" sobre fundo branco, sem transparência).
- [ ] URLs EVOX de termos, privacidade, ajuda e contato (itens ocultos enquanto vazias).
- [ ] STUN/TURN próprio da EVOX (vazio; STUN desligado até existir).
- [x] Transporte/porta confirmados pela EVOX em 2026-12-09: UDP 5060 em `sip.evox.net.br` e `suite.evox.net.br`.
- [ ] Configuração Firebase da EVOX (`GoogleService-Info.plist` do projeto `br.net.evox.softphone`), criada no
      console do Firebase e fornecida localmente/por secret do CI.
- [ ] Registrar os App Groups `group.br.net.evox.softphone*` e os Bundle IDs no Apple Developer quando a conta
      existir.
- [ ] Assinatura e TestFlight quando a conta Apple Developer da EVOX existir.
