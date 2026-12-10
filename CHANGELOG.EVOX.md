# Changelog — EVOX Fone (iOS)

> Este arquivo registra as mudanças do fork EVOX Fone. O `CHANGELOG.md` do upstream permanece intacto.

## [0.2.0] — 2026-12-10

### Adicionado

- Identidade visual EVOX: ícone, cores primária/secundária/intermediária e logotipo horizontal.
- Assistente EVOX com escolha entre "Linha EVOX" (`sip.evox.net.br`) e "PABX Empresarial"
  (`suite.evox.net.br`), apenas usuário e senha, transporte UDP 5060.
- Conta exibida como "serviço - usuário".

### Alterado

- Vídeo, chat, reuniões, conferência, LIME e RLS desligados.
- Domínios, STUN, logs, verificação de versão e links da Belledonne removidos ou desligados.
- Textos visíveis revisados para EVOX Fone.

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
