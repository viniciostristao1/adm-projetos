# Taskix (adm-projetos)

App Android (Flutter) de **pastas de projetos com caixas de texto** (Tarefas / Futuro), listas numeradas, to-do, links, comentários, temas e backup — com a **Muse**, assistente de chat de IA (voz, pronúncia e conhecimento pessoal) que mora num proxy na VPS.
O nome que aparece no celular é **Taskix**; a pasta, o repositório e o pacote continuam `adm-projetos`/`adm_projetos`.

- **Versão atual:** a do `pubspec.yaml` (conferida no [`AGENTS.md`](AGENTS.md) §7). O app mostra a versão no topo da tela inicial.
- **Nuvem (Firebase) é manual**, por botão nas Configurações. O conteúdo do usuário é protegido por snapshot por versão, `.bak` e guarda anti-esvaziamento (REGRA DE OURO do `AGENTS.md` §1).

## Baixar o app (Android)
O CI publica a cada versão na release fixa `v0.1.0`. Baixe o APK **versionado** (à prova de cache) e instale **por cima**, sem desinstalar:
`https://github.com/viniciostristao1/adm-projetos/releases/download/v0.1.0/taskix-v0.1.<N>.apk`
(página: `https://github.com/viniciostristao1/adm-projetos/releases/tag/v0.1.0`; o número N é o da versão no topo do app / no `AGENTS.md` §7).

## Para quem trabalha no projeto (inclusive IA)
- **Comece pelo [`AGENTS.md`](AGENTS.md)** (regras, release, estado atual, mapa do código, changelog). A Muse tem guia próprio: [`MUSE.md`](MUSE.md). Limites da VPS: [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md).
- Verificação (na raiz): `flutter analyze` e `flutter test -j 1` — o CI só compila o APK; ele não roda testes.
- Build do APK só na nuvem (GitHub Actions). Repositório **público**: nenhum segredo nem dado pessoal.
