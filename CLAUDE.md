# CLAUDE.md — Taskix (adm-projetos)

Carregado automaticamente em toda sessão do Claude Code neste repo. Curto de propósito: as regras vivem em `AGENTS.md`
(não duplique aqui).

1. **Ler o `AGENTS.md` inteiro (§0 a §8) antes de agir** — única entrada. **REGRA DE OURO (§1): nunca apagar o conteúdo do usuário** (snapshot, `.bak`, guarda anti-esvaziamento, `backup_test`).
2. **Ao abrir a sessão:** `git pull`, `git status -sb`, o topo do `APRENDIZADOS.md` e, se for mexer na Muse (chat/voz/pronúncia/conhecimento), o `MUSE.md`.
3. **Use as skills** (`.claude/skills/`): `publicar-taskix` e `muse-servidor`.
4. **Versão em 3 lugares com o mesmo N:** `pubspec`, `lib/versao.dart` (`dart tool/gerar_versao.dart`) e entrada `- **V0.1.N` no topo do `CHANGELOG.md`; commit + push imediatos; o link entregue é o do APK versionado.
5. **Verificação = `PROTOCOLO_VPS.md`:** `analyze` + `test -j 1`, um por vez, na raiz; o CI **não** roda testes; APK só pelo CI.
6. **Muse = dois lados** (app + `/opt/taskix-chat`): pronúncia nos 2 dicionários; servidor só com o "pode executar" do usuário. Nuvem Firebase é **manual** — não re-introduzir sync automático.
7. Repo **PÚBLICO**: nenhum segredo/dado do usuário; redesenho grande = preview + OK antes; **NÃO é trading**.
