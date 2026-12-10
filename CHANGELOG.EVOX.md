# Changelog — EVOX Fone (iOS)

> Este arquivo registra as mudanças do fork EVOX Fone. O `CHANGELOG.md` do upstream permanece intacto.

## [0.1.0] — 2026-12-09

### Adicionado

- Identidade EVOX: Bundle IDs/App Groups `br.net.evox.softphone*`, nome exibido "EVOX Fone", ícone temporário e
  avisos de fork no README/FORK.
- Workflow de CI iOS (build de simulador sem assinatura).
- Firebase opcional no build: `GoogleService-Info.plist` não é versionado e as chamadas de configuração são
  protegidas.

### Alterado

- `MARKETING_VERSION` `0.1.0`; build number do CI usa o número da execução.
- SDK iOS mantido em `5.5.46` (`Package.resolved`).
