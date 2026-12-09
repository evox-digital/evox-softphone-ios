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

## Alterações no núcleo (arquivos do projeto-base)

| Arquivo | O que mudou | Motivo | Data | Contribuível ao upstream? |
|---|---|---|---|---|
| `README.md` | Seção de identificação do fork no topo | Transparência GPLv3 | 2026-12-09 | Não (específico do fork) |

## Extensões próprias (código novo, fora do núcleo)

| Pasta/módulo | Propósito |
|---|---|
| — | Nenhuma extensão própria até o momento |

## Configurações de segurança alteradas em relação ao padrão

- `GoogleService-Info.plist` (configuração Firebase da Belledonne) será removido do versionamento e incluído no
  `.gitignore`; cada build usa a configuração Firebase da EVOX, que não é commitada.
- Sem Team ID nem assinatura configurados (conta Apple Developer da EVOX ainda não existe).

## Pendências

- [ ] Ícone definitivo do app (identidade visual da EVOX ainda não definida). Ícone temporário "EVOX" registrado
      nos assets; ver `docs/PROGRESS.md` do repositório privado.
- [ ] Configuração Firebase da EVOX (`GoogleService-Info.plist` do projeto `br.net.evox.softphone`), criada no
      console do Firebase e fornecida localmente/por secret do CI.
- [ ] Assinatura e TestFlight quando a conta Apple Developer da EVOX existir.
