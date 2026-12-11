# Changelog — EVOX Fone (iOS)

> Este arquivo registra as mudanças do fork EVOX Fone. O `CHANGELOG.md` do upstream permanece intacto.

## [0.3.0] — 2026-12-10

### Adicionado

- Shell EVOX com Início ("Suas linhas", recentes) e barra inferior Início / teclado / Contatos.
- Discador em painel com "Ligar por" (a chamada sai pela conta escolhida) e teclado DTMF.
- Tela "Em chamada" EVOX com mudo, teclado, viva-voz, espera, transferir, áudio e "Desligar" largo, nos dois temas.
- Configurações EVOX com Aparência (Escuro padrão/Claro), Minhas linhas, Notificações, Áudio e Sobre (versão e
  licença GPLv3), mantendo as configurações avançadas do upstream acessíveis.
- Contatos e histórico com os tokens EVOX, reaproveitando os ViewModels do upstream.
- Tema escuro habilitado no app (trava `UIUserInterfaceStyle = Light` removida), com troca imediata e persistida.
- Fontes Inter/Poppins registradas no app (OFL).

### Alterado

- Botão "Ligar" com o verde `#15803D` (5,0:1 com texto branco) nos dois temas.

## [0.2.1] — 2026-12-10

### Alterado

- Botão "Entrar" desabilitado com contraste legível: texto `#5E5160` sobre `#F3E6EE` (6,15:1).
- Links da Belledonne removidos das traduções de todos os idiomas; remoção de conta sem `sip.linphone.org`.

### Corrigido

- Caracteres corrompidos ("serviço", "Usuário") no assistente EVOX.

### Segurança

- Provisionamento remoto: esquema `linphone-config` removido e aplicação automática desligada.
- Domínio do serviço fixo no login EVOX; usuário com `@`, `:`, `/` ou espaços é recusado.
- Container do App Group (credencial SIP/HA1 e logs) excluído do backup.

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
