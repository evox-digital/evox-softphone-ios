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
| `README.md` | Seção de identificação do fork no topo | Transparência GPLv3 | 2026-12-09 | Não |

## Extensões próprias (código novo, fora do núcleo)

| Pasta/módulo | Propósito |
|---|---|
| — | Nenhuma extensão própria até o momento |

## Configurações de segurança alteradas em relação ao padrão

- `GoogleService-Info.plist` removido do versionamento; cada build usa a configuração Firebase da EVOX, que não é
  commitada.
- Sem Team ID nem assinatura configurados (conta Apple Developer da EVOX ainda não existe).
- O CI cria um `GoogleService-Info.plist` mínimo apenas para compilar enquanto não há secret com a configuração
  real da EVOX.

## Pendências

- [ ] Ícone definitivo do app (identidade visual da EVOX ainda não definida). Ícone temporário "EVOX" registrado
      nos assets; ver `docs/PROGRESS.md` do repositório privado.
- [ ] Configuração Firebase da EVOX (`GoogleService-Info.plist` do projeto `br.net.evox.softphone`), criada no
      console do Firebase e fornecida localmente/por secret do CI.
- [ ] Registrar os App Groups `group.br.net.evox.softphone*` e os Bundle IDs no Apple Developer quando a conta
      existir.
- [ ] Assinatura e TestFlight quando a conta Apple Developer da EVOX existir.
