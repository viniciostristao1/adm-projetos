---
name: publicar-taskix
description: Publica uma versão nova do Taskix (/root/adm-projetos) — checagens locais (analyze + testes incl. backup_test), versão nos TRÊS lugares com o mesmo N (pubspec, lib/versao.dart gerado, entrada "- **V0.1.N" no AGENTS §8.6), commit + push imediatos, CI verde, conferência do asset taskix-v0.1.N.apk na release v0.1.0 e entrega do link versionado + número da versão. Usar ao terminar uma mudança aprovada no app ("publica", "manda o APK", "solta a versão") ou quando o fluxo do AGENTS §4 chegar na entrega. Não usar para mudança só de documentação/skills (commit + push, sem versão) nem para mexer na Muse no servidor (skill muse-servidor) nem para compilar Android local (só CI).
---

# Publicar versão — Taskix

Fonte da verdade: `AGENTS.md` §1 (REGRA DE OURO), §3, §4 e §5, `test/versao_test.dart` e `.github/workflows/build-apk.yml`. Se divergir do AGENTS, vale o AGENTS (e conserte esta skill).

## Portão
- **REGRA DE OURO (AGENTS §1): nunca apagar o conteúdo do usuário.** Mudou `Storage`/`models`/leitura-escrita? Manter a cadeia (snapshot por versão, `.bak`, guarda anti-esvaziamento) e `test/backup_test.dart` verde. Nunca chamar `Storage.substituir()` sem necessidade.
- **Redesenho grande = preview + OK do usuário antes de publicar** (a V0.1.237 foi reprovada e revertida na V0.1.238). Mudança pontual pedida pelo usuário: fechar o ciclo (push → CI → link) sem pedir de novo.
- Só documentação/skills? → commit + push, **sem** versão (o CI só dispara em `lib/`, `pubspec.yaml`, `android/` e no workflow).
- **Nunca** `flutter build` local. **O CI não roda `analyze` nem `test`:** a verificação local é obrigatória.
- Repositório PÚBLICO: nenhum segredo (`*.jks`, `key.properties`, `google-services.json`), dado pessoal ou texto de projeto do usuário no diff.

## Passos
1. **Pré-voo:** `cd /root/adm-projetos && git pull && git status -sb`. Arquivo de outra sessão no status: não incluir. Última versão: `grep '^version:' pubspec.yaml` e `gh release view v0.1.0 --json name --jq .name`.
2. **Verificar** (`free -h` antes; **um por vez**), na raiz: `/root/flutter/bin/flutter analyze` (sem erro/warning; hoje 14 infos antigos) e `/root/flutter/bin/flutter test -j 1` (verde).
3. **Versão nos 3 lugares, mesmo N:**
   1. `pubspec.yaml` → `version: 0.1.N+N` (os dois números sobem juntos);
   2. `dart tool/gerar_versao.dart` (regenera `lib/versao.dart`, que é GERADO — não editar à mão);
   3. entrada `- **V0.1.N — <resumo>:** …` no `AGENTS.md` §8.6, **no topo** da lista em ordem decrescente (subseção "Chat com IA", logo acima da entrada mais nova).
   Rodar `flutter test test/versao_test.dart -j 1`.
4. **§7 do AGENTS:** versão, nº de testes, o que mudou. Se a estrutura mudou, §8.
5. **Commit + push imediatos** (nunca deixar a versão só local): `git add <só o que é seu> && git commit -m "V0.1.N: <resumo>" && git push` (com a linha de atribuição do Claude).
6. **CI:** `gh run list --workflow=build-apk.yml -L 1` → `gh run watch <id> --exit-status` (~13 min). Falhou → `gh run view <id> --log-failed`, corrigir, nova versão. Parado em `in_progress` sem log por muito tempo → cancelar e `gh workflow run build-apk.yml`.

## Conferência
```bash
gh run list --workflow=build-apk.yml -L 1 --json conclusion --jq '.[0].conclusion'          # success
gh release view v0.1.0 --json assets --jq '[.assets[].name] | map(select(test("taskix-v0.1.N.apk")))'   # troque N
curl -sIL -o /dev/null -w '%{http_code}\n' https://github.com/viniciostristao1/adm-projetos/releases/download/v0.1.0/taskix-v0.1.N.apk   # 200
git status -sb   # sincronizado; nada de flutter/dart rodando
```

## Entrega
Mensagem ao usuário: **"Versão publicada: V0.1.N"**, o link **versionado** `https://github.com/viniciostristao1/adm-projetos/releases/download/v0.1.0/taskix-v0.1.N.apk` (nunca o `app-release.apk` de nome fixo), "instale por cima, não desinstale" (desinstalar aciona o backup do Android que restaura estado antigo), o commit e 1–3 itens do que re-testar. Só enviar depois do CI `success` e do asset existir.
Se a mudança é visível ao usuário e o `projetos.md` da Muse precisa saber, usar a skill `muse-servidor` (com o "pode executar" do usuário).

## Nunca
- Subir pubspec sem a entrada do changelog (ou o contrário) ou editar `lib/versao.dart` à mão; mandar link sem conferir o asset.
- Re-introduzir sync automático da nuvem; reatribuir `_projetos` em vez de mutar no lugar (AGENTS §8.6); remover o `_debounce` de 2 s.
- Commitar `android/key.properties`/`*.jks`/`google-services.json`; usar `http` package (usar `dart:io` `HttpClient`).
