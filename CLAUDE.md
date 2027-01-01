# CLAUDE.md — Taskix (adm-projetos)

Carregado automaticamente em toda sessão do Claude Code neste repo. Curto de propósito: as regras vivem em `AGENTS.md`
(não duplique aqui).

1. **Ler o `AGENTS.md` inteiro (§0 a §8) antes de agir** — única entrada. **REGRA DE OURO (§1): nunca apagar o conteúdo do usuário** (snapshot, `.bak`, guarda anti-esvaziamento, `backup_test`).
2. **Ao abrir a sessão:** `git pull`, `git status -sb`, o topo do `APRENDIZADOS.md`.
3. **Use as skills** (`.claude/skills/`): `publicar-taskix` e `ponte-taskix` (anotar e lembrar pelo chat). A `muse-servidor` só vale se o dono quiser a Muse de volta.
4. **Versão em 3 lugares com o mesmo N:** `pubspec`, `lib/versao.dart` (`dart tool/gerar_versao.dart`) e entrada `- **V0.1.N` no topo do `CHANGELOG.md`; commit + push imediatos; o link entregue é o do APK versionado.
5. **Verificação = `PROTOCOLO_VPS.md`:** `analyze` + `test -j 1`, um por vez, na raiz; o CI **não** roda testes; APK só pelo CI.
6. **Ponte com o chat** (`ponte/LEIA-ME.md`): só acrescenta; o texto das notas não sai do celular; endereço e chave nunca no repositório (público). Nuvem Firebase é **manual** — não re-introduzir sync automático.
7. Repo **PÚBLICO**: nenhum segredo/dado do usuário; redesenho grande = preview + OK antes; **NÃO é trading**.
