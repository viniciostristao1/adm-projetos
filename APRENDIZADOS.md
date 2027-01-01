# Aprendizados — Taskix

Diário técnico. A entrada mais nova fica no topo; ao abrir a sessão, leia as ~5 primeiras (AGENTS §0).

Entra aqui cada vez que o usuário precisou pedir para desfazer ou corrigir algo, e cada erro novo que custou tempo (AGENTS §5). Cada entrada tem:

- **Causa:** o que deu errado e por quê.
- **Feito:** o que mudou (arquivos, versão).
- **Validação:** como foi conferido (teste, comando, print).

Se a entrada nova é a 2ª ou 3ª na mesma área em pouco tempo, falta teste ali: avise o usuário e crie o teste antes de seguir. Passou de ~10 entradas, as mais velhas vão para `docs/aprendizados/`. O que veio antes deste diário está no [`CHANGELOG.md`](CHANGELOG.md) e em [`docs/decisoes.md`](docs/decisoes.md).

## 2027-01-01 — Lembrete recorrente sumia da lista, mas continuava tocando
- **Causa:** ao abrir o app, a limpeza dos lembretes vencidos olhava só a data da primeira vez; o diário e o semanal eram tratados como vencidos no dia seguinte. Sem aparecer na lista, não havia como cancelar.
- **Feito:** `lib/lembretes.dart` só descarta vencido quem não repete (V0.1.239). Achado ao revisar o arquivo, não por relato.
- **Validação:** `test/lembretes_lista_test.dart`.

## 2026-12-10 — AGENTS grande e com instruções que se contradiziam
- **Causa:** o `AGENTS.md` tinha 203 KB, lidos inteiros em toda sessão, e 84 KB eram o changelog. Ele também se contradizia: `git add -A` contra o "só os seus arquivos" da skill de publicar, "161 testes" contra 195, "o teste falha o CI" (o CI não roda testes) e build local listado como comando útil.
- **Feito:** auditoria de prompt: changelog para o `CHANGELOG.md`, decisões para o `docs/decisoes.md`, lista histórica de testes apagada, comandos e tom corrigidos, `test/versao_test.dart` lendo o `CHANGELOG.md`, este diário criado. Sem versão nova (só documentação e testes).
- **Validação:** `flutter test test/versao_test.dart test/docs_padrao_test.dart -j 1` e `flutter analyze`, com o resultado na mensagem do commit.
