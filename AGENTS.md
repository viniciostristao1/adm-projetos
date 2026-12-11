# Taskix (adm-projetos) — AGENTS.md (guia único e referência canônica)

> Documento de referência para IA e desenvolvedores. **Toda alteração no app deve manter este arquivo atualizado.**
> É o **único arquivo de entrada** do projeto (não existe `INICIO.md`; o papel dele é do §0 e do §8). Numeração fixa §0–§8; textos antigos usam outra, e a tabela de equivalência está no topo do [`CHANGELOG.md`](CHANGELOG.md).
> O app aparece como **"Taskix"**; a pasta/repo/pacote seguem `adm-projetos`/`adm_projetos`.

## 0. Ordem de leitura, papéis dos documentos e skills

1. **Este `AGENTS.md` inteiro** (§0 a §8) — principalmente a **REGRA DE OURO** do §1.
2. O topo do [`APRENDIZADOS.md`](APRENDIZADOS.md) (as ~5 entradas mais novas): erros e correções recentes, para não repetir.
3. [`MUSE.md`](MUSE.md) — se for mexer na Muse (chat, voz, pronúncia, conhecimento): mudar a Muse quase sempre envolve **dois lados** (app + proxy na VPS).
4. [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md) — como rodar `analyze`/testes sem derrubar a VPS compartilhada.
5. O código da área (`lib/…`; mapa no §8.2). Antes de mexer numa área, procure no [`CHANGELOG.md`](CHANGELOG.md) as entradas dela (pelo nome do arquivo, da tela ou da função): várias correções e comportamentos estão descritos só lá.

| Documento | Papel |
|---|---|
| `AGENTS.md` | regras, fluxo, estado atual (§7) e mapa do projeto (§8): o que vale hoje |
| `CHANGELOG.md` | uma entrada por versão, a mais nova no topo; o `test/versao_test.dart` confere a mais nova com o `pubspec` |
| `APRENDIZADOS.md` | diário: cada correção pedida pelo usuário ou erro novo, com causa, o que foi feito e como foi validado (§5) |
| `docs/decisoes.md` | decisões já tomadas, com o motivo; antes de reabrir uma, leia a linha dela |
| `IMPOSSIVEL.md` (criar no primeiro caso) | o que se tentou e não deu, com o motivo; ler antes de propor algo novo |
| `CLAUDE.md` | lembrete curto carregado pelo Claude Code; aponta para cá |
| `README.md` | vitrine curta (o que é + link do APK) |
| `MUSE.md` | guia da Muse: arquitetura app×proxy, voz, pronúncia (2 lugares), conhecimento, modos, modelo |
| `PROTOCOLO_VPS.md` | limites da VPS e ordem dos comandos |
| `ideias_botoes/` | mockups SVG de botões (referência de design; não é código) |

### Skills do projeto (`.claude/skills/`, com link em `/root/.claude/skills/`)

| Skill | Por que existe | Quando usar | Como operar | Fonte da verdade |
|---|---|---|---|---|
| [`publicar-taskix`](.claude/skills/publicar-taskix/SKILL.md) | a versão vive em 3 lugares (`pubspec`, `lib/versao.dart` gerado e a entrada `- **V0.1.N` do `CHANGELOG.md`) e já houve dessincronia (V0.1.163); o link certo é o do APK versionado | ao terminar uma mudança aprovada no app ("publica", "manda o APK", "solta a versão") | checagens, bump nos 3 lugares, push, CI, conferir o asset, entregar o link | §4, §1 (REGRA DE OURO), `test/versao_test.dart`, `.github/workflows/build-apk.yml` |
| [`muse-servidor`](.claude/skills/muse-servidor/SKILL.md) | a Muse mora em dois lados (app e `/opt/taskix-chat`, **fora desta pasta**); pronúncia vive em 2 dicionários e o serviço precisa reiniciar | corrigir pronúncia, mudar conhecimento (`conhecimento/*.md`), prompt/modo ou modelo da Muse no servidor | roteiro com cópia de segurança, os dois lados, `systemctl restart taskix-chat`, `/health`; **só com o "pode executar" do usuário, a cada vez** | `MUSE.md` §4, §7, §8 e §9 |

## 1. Regras de ouro

### ⚠️ REGRA DE OURO — NUNCA APAGAR O CONTEÚDO DO USUÁRIO


> **Ao criar QUALQUER nova versão (V0.1.x), a IA deve garantir que o update
> não apague nem sobrescreva o conteúdo que o usuário escreveu no app.**

Checklist antes de publicar uma versão nova:

1. **Não mexer nos dados sem proteção** — qualquer mudança em
   `Storage`/`models`/fluxo de leitura/escrita deve manter (ou reforçar) a
   cadeia de proteção do V0.1.45:
   - Snapshot por versão (`adm_projetos.json.v<versao>` antes de qualquer
     leitura/escrita quando a versão muda);
   - `.bak` da versão anterior antes de cada gravação;
   - Guarda anti-esvaziamento (gravação com lista VAZIA nunca sobrescreve um
     arquivo com conteúdo, exceto exclusão explícita do último projeto via
     `liberarEsvaziamento()`);
   - Reparo automático de JSON danificado + cópia `.corrompido` + restauração
     da cadeia principal → `.bak` → snapshots.
2. **Nunca chamar `Storage.substituir()` sem necessidade** (importar backup e
   "Baixar da nuvem" são os únicos lugares legítimos, ambos com confirmação).
3. **Nunca escrever uma lista vazia por cima de dados existentes** (a guarda
   do `_gravar` bloqueia; não remover nem contornar).
4. **Testes de regressão de dados** — `flutter test` deve passar com o
   `test/backup_test.dart` (11 testes que cobrem .bak, snapshots, reparo,
   guarda anti-esvaziamento). NÃO remover esses testes ao refatorar.
5. **Bump de versão** — sempre incrementar o `version:` do `pubspec.yaml` e
   regenerar `lib/versao.dart` (`dart tool/gerar_versao.dart`) ao publicar
   (fluxo no §4; `test/versao_test.dart` garante).

> Histórico do incidente que originou esta regra: um usuário perdeu todo o
> conteúdo após atualizar o app — o arquivo de dados foi sobrescrito em algum
> momento entre versões. As proteções da V0.1.42–45 existem para que isso
> nunca mais aconteça; respeitá-las é obrigatório.

### Restrições e cuidados


- **⚠️ NUNCA apagar/sobrescrever o conteúdo do usuário** — ver a "REGRA DE
  OURO" no topo deste arquivo: snapshot por versão, `.bak`, guarda
  anti-esvaziamento e testes de `backup_test.dart` são OBRIGATÓRIOS em toda
  nova versão.
- **NÃO usar `http` package** — usar `dart:io` `HttpClient` para requisições (app Android-only, não precisa de compatibilidade web).
- **Não remover `_debounce` de 2s** — necessário para ditado por voz.
- **Não usar `const` com acesso a campo de instância** (ex: `const FloatingActionButtonThemeData(backgroundColor: AppCores.azul.fab)` — dá erro de compilação).
- **Antes de commitar:** `flutter analyze` sem erro nem warning novo e `flutter test -j 1` verde (comandos no §3, contagem no §7).
- **Nunca commitar `android/key.properties` ou `*.jks`** — já no `.gitignore`.
- **Assinatura do APK é fixa** — permite atualizar o app sem desinstalar.
- **VPS fraca (~4 GB, dividida com o robô do trading e outros apps):** sem build local de APK (o CI faz); para `analyze`, testes e processos, siga o [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md).

- **Projeto isolado:** só `/root/adm-projetos/`. NUNCA tocar em `/root/trading*` nem nos outros apps (`/root/calistenia_app`, `/root/carlog_app`, `/root/lista_app`, `/root/xadrez_mate`, `/root/orcamento-web`, `/root/livros_app`, `/root/nestwallet`). Mexer na Muse no servidor (`/opt/taskix-chat`) só pela skill `muse-servidor`, com o "pode executar" do usuário.
- **Repositório PÚBLICO:** nada de segredo, dado pessoal ou texto de projeto/nota do usuário em commit, documento ou teste novo (use dado fictício). `android/app/google-services.json` e `*.jks` ficam fora do git.

## 2. Convenções de código


#### Adicionar nova cor ao tema
1. Adicionar campo `final Color` em `AppCores` (`cores.dart`)
2. Atualizar construtor, `copyWith`, `lerp`
3. Definir valor nas 7 constantes (`azul`, `escuro`, `neumB`, `bege`, `claude`, `onix`, `luz`)
4. Acessar via `Theme.of(context).extension<AppCores>() ?? AppCores.azul`

#### Adicionar novo botão na barra da caixinha
- Usar `_BotaoMini(icone:, tooltip:, onTap:, cor: onBarra)` dentro do `Row` da barra de ferramentas em `_CaixaNotaState.build`.

#### Adicionar nova tela
- Criar arquivo `lib/nova_tela.dart` com `StatefulWidget`
- Navegar via `Navigator.push(context, MaterialPageRoute(builder: (_) => NovaTela(...)))`
- Após retorno, chamar `_salvar()` + `setState()` se necessário.

#### Dependências
A lista e as versões estão no `pubspec.yaml`. O que não se deduz dele:
- Sem o pacote `http`: requisições usam `dart:io` `HttpClient` (o app é só Android).
- `flutter_local_notifications` + `timezone` (lembretes) exigem core library desugaring no `app/build.gradle.kts` (`desugar_jdk_libs`).
- `crypto` só faz o hash salgado (SHA-256) da senha de projeto; não criptografa conteúdo (`seguranca.dart`).
- `firebase_core`, `firebase_auth` e `cloud_firestore` são a nuvem manual por botão (§8.6).
- `google_mlkit_text_recognition` faz o OCR local; `quick_actions`, o atalho "Nova nota" ao segurar o ícone (`_ProjetosScreenState`).

## 3. Verificação local (comandos exatos)

Antes: `free -h` (veja [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md)). **Um comando pesado por vez**, na raiz do repositório (o app está na raiz, não em `app/`):

```bash
cd /root/adm-projetos
/root/flutter/bin/flutter analyze          # esperado: nada novo (14 avisos antigos em 2026-12-11: 12 infos e 2 warnings em lib/, ver §7)
/root/flutter/bin/flutter test -j 1        # esperado: "All tests passed!" (195 em 2026-12-02: 187 + 8 do guarda de documentação)
```

**Guardas de documentação/versão:** `test/versao_test.dart` (`versao.dart` = `pubspec` = entrada mais nova `- **V0.1.N` do `CHANGELOG.md`) e `test/docs_padrao_test.dart` (numeração §0–§8, citações `AGENTS §N`, links, `CLAUDE.md` ≤ 15 linhas, skills ligadas no AGENTS).
⚠️ **O CI NÃO roda `analyze` nem `test`** (o workflow só faz `pub get`, gera `lib/versao.dart` e compila): quem garante é a VPS, antes do push.

### Comandos úteis

```bash
# Commit + push: só os seus arquivos (a identidade do git já está configurada)
cd /root/adm-projetos && git add <caminhos> && git commit -m "<mensagem>" && git push

# Acompanhar o build do APK (~13 min) e ver o motivo de uma falha
gh run list --workflow=build-apk.yml -L 1
gh run watch <id> --exit-status
gh run view <id> --log-failed

# Baixar o APK da release
gh release download v0.1.0 --repo viniciostristao1/adm-projetos --clobber
```

Depois de um push que gera APK, acompanhe o CI e avise o usuário do resultado, com sucesso ou falha. Build parado em `in_progress` sem log por muito tempo: cancele e rode `gh workflow run build-apk.yml`.

## 4. Versão, release e CI

### CI/CD — build do APK


**Trigger:** push na `main` (pastas `lib/`, `pubspec.yaml`, `android/`, `.github/workflows/`) + manual (`workflow_dispatch`).

**Fluxo:**
1. Checkout + Java 17 + Flutter 3.44.7
2. `flutter pub get`
3. Decodifica `secrets.KEYSTORE_BASE64` → `android/app/upload-keystore.jks`
4. Cria `android/key.properties` com senhas do `secrets.KEYSTORE_PASSWORD`
5. `flutter build apk --release`
6. Publica na release `v0.1.0`: sobe **`taskix-v<versao>.apk`** (nome VERSIONADO,
   à prova de cache — cada versão é um download distinto) + o `app-release.apk`
   fixo (compat.), e ajusta título/notas da release para a versão atual. ⚠️
   Motivo (V0.1.62): reinstalar do mesmo nome `app-release.apk` servia APK em
   CACHE → usuário reinstalava versão velha achando que atualizou. Sempre
   orientar a baixar o **`taskix-v<versao>.apk`** e conferir a versão no topo da
   tela inicial.

**Secrets necessários:** `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`

**Keystore local:** `android/app/upload-keystore.jks` + `android/key.properties` (não commitados — `.gitignore` ignora `*.jks` e `key.properties`).

### Fluxo de release (versão do app)


A cada publicação de APK:

1. **Versão em TRÊS lugares, com o MESMO número N** (fonte única = `pubspec.yaml`):
   1. **Bumpar** o `version:` do `pubspec.yaml` (`0.1.163+163` → `0.1.164+164`).
   2. **Regenerar** `lib/versao.dart` com `dart tool/gerar_versao.dart` (o CI
      também gera a cada build).
   3. **Adicionar** a entrada no topo do [`CHANGELOG.md`](CHANGELOG.md) (a mais nova
      primeiro), no formato `- **V0.1.N — <resumo>:** …`, com o mesmo `N` do pubspec.
   O `test/versao_test.dart` confere os três (`versao.dart` = `pubspec` = entrada mais
   nova do `CHANGELOG.md`). Ele roda no `flutter test` local, que é obrigatório antes
   do push, porque o CI não roda testes (já houve dessincronia na V0.1.163).
2. A versão aparece no topo da tela principal (ao lado de "ADM-projetos") —
   o usuário confirma que está rodando o APK certo.
3. **Informar o número da versão na resposta do chat** (ex.: "Versão publicada: **V0.1.23**").
4. **Mande o link direto do APK versionado na resposta** (pedido do usuário, ao
   terminar qualquer tarefa que gera build). O CI sobe dois assets na release fixa
   `v0.1.0`: `app-release.apk` (nome fixo) e `taskix-v0.1.<N>.apk` (versionado).
   Mande o **versionado**:
   `https://github.com/viniciostristao1/adm-projetos/releases/download/v0.1.0/taskix-v0.1.<N>.apk`
   Só envie depois que `gh run list --workflow=build-apk.yml` mostrar
   `completed success` e o asset existir (`gh release view v0.1.0 --json assets`).
5. **Faça commit e push logo depois do bump:** `git add <caminhos> && git commit -m "V0.1.<N>: <resumo>" && git push`,
   e só então envie o link do passo 4. Sem push, o CI não gera o APK e o usuário fica sem link (aconteceu na V0.1.76).

## 5. Definição de pronto

- [ ] `flutter analyze` sem erro/warning novo (os antigos estão no §7) e `flutter test -j 1` verde (inclui `backup_test.dart` — a REGRA DE OURO do §1 — e `versao_test.dart`).
- [ ] Conteúdo do usuário protegido: nenhuma mudança em `Storage`/`models`/leitura-escrita sem manter a cadeia de proteção (snapshot por versão, `.bak`, guarda anti-esvaziamento).
- [ ] Versão nos **três** lugares com o mesmo N (`pubspec`, `lib/versao.dart` gerado, entrada `- **V0.1.N` no topo do `CHANGELOG.md`) e commit + push **imediatos**.
- [ ] Pedido do usuário para desfazer ou corrigir algo, ou erro novo: entrada no topo do [`APRENDIZADOS.md`](APRENDIZADOS.md) (causa, o que foi feito, como foi validado). Se for a 2ª ou 3ª entrada na mesma área em pouco tempo, falta teste ali: avise o usuário e crie o teste antes de seguir.
- [ ] CI `completed success` e o asset `taskix-v0.1.N.apk` existe na release `v0.1.0`; **link versionado + número da versão enviados ao usuário**.
- [ ] Nenhum segredo/dado pessoal no diff; nada fora de `/root/adm-projetos/` (Muse no servidor = skill `muse-servidor`).
- [ ] **Atualizar o §7 deste arquivo** (versão, nº de testes, pendências) e o §8 se a estrutura mudou.
- [ ] `git status` limpo, nada de `flutter`/`dart` rodando.

## 6. Canal externo

- **GitHub Releases (distribuição):** o CI publica na release fixa `v0.1.0` (sobrescreve a cada build) os assets `taskix-v<versão>.apk` (versionado, à prova de cache) e `app-release.apk` (nome fixo). Link ao usuário = o versionado (§4).
- **Muse (proxy FastAPI)** em `/opt/taskix-chat/` (serviço systemd `taskix-chat`, porta 8092; `conhecimento/` e `app.py`): fora desta pasta e em produção — roteiro e travas na skill `muse-servidor` e no `MUSE.md`. A chave do gateway de IA (`oc_sk_…`) vive **só** no `.env` do servidor e **nunca** aparece em repositório, relatório ou resposta; o app não carrega segredo de IA (auth = login Firebase do usuário).
- **Firebase (nuvem):** **100% MANUAL por botão** (Configurações) desde a V0.1.24 — **NÃO re-introduzir sync automático** (causa histórica de perda de texto; detalhe no §8.6).
- **Espelho no Claude:** aposentado em 2026-12-09 a pedido do dono (a pasta `/root/muse-claude/` foi apagada). Não há cópia para atualizar; o assistente pessoal dele no Claude Code tem contexto próprio e separado (`MUSE.md` §7).
- **Assinatura:** keystore de upload fixa (secrets `KEYSTORE_BASE64`/`KEYSTORE_PASSWORD`); permite atualizar por cima sem desinstalar.

## 7. Estado atual (conferido em 2026-12-02)

- **Versão:** `pubspec.yaml` `0.1.238+238` = `lib/versao.dart` (`V0.1.238`) = Release *Latest* "Taskix v0.1.238" (tag fixa `v0.1.0`; assets `taskix-v0.1.232…238.apk` e `app-release.apk`). O link versionado `…/releases/download/v0.1.0/taskix-v0.1.238.apk` responde HTTP 200. Último CI: sucesso. Repositório **PÚBLICO**, `main` sincronizado, árvore limpa.
- **Layout:** a V0.1.238 **reverteu** o redesign da V0.1.237 (pílulas + dock + barra única + tema Nordic Azul, reprovado pelo usuário) e voltou exatamente ao layout da V0.1.236. Redesenho grande = preview + OK do usuário antes de publicar.
- **Verificação:** `flutter analyze` → 14 avisos antigos, conferidos em 2026-12-11: 12 infos e 2 warnings (`lib/main.dart:100`, `_temaBase` não usado; `lib/projetos_screen.dart:919`, `!` sem efeito). Em 2026-12-02 o texto dizia "14 infos, nenhum warning". Não corrigidos: mexer em `lib/` gera versão nova; `flutter test -j 1` → **195 testes, todos verdes** (187 + 8 do guarda `docs_padrao_test`; o texto antigo dizia 161/185). **O CI não roda `analyze` nem `test`** (o texto antigo dizia que o `flutter test` falha o CI — não é verdade no workflow atual).
- **Muse (servidor):** serviço `taskix-chat` ativo e `/health` responde `ok` com modelo `gpt-5.6-luna`. O `MUSE.md` §8 ainda diz "Padrão = `deepseek-v4.1-flash`" — **possivelmente desatualizado**; não conferi o `.env` (por regra, a chave e o `.env` não são lidos/mostrados). Conferir com o usuário antes de corrigir o `MUSE.md`.
- **Numeração antiga:** `lib/editor.dart:59` (comentário) ainda diz "ver AGENTS.md §6" — hoje o §6 é "Canal externo"; o assunto está no §8.6. **Não corrigido** por ser código; a tabela de equivalência está no topo do `CHANGELOG.md`.
- **Documentação (2026-12-10, sem versão nova):** pela auditoria de prompt, o changelog saiu do §8.6 para o `CHANGELOG.md` e as decisões do §8.7 para `docs/decisoes.md`; a lista histórica de testes do §3 foi apagada; criado o `APRENDIZADOS.md`; o `test/versao_test.dart` passou a ler o `CHANGELOG.md`. O AGENTS caiu de 203 KB para cerca de 88 KB.
- **Arquivos soltos na raiz:** 4 prints (`Screenshot_…`) e 4 imagens `file_…png` ficam versionados; não mexi.
- **Não conferi:** o conteúdo de `/opt/taskix-chat/conhecimento/` e `app.py` (fora desta pasta); `.env` do servidor; estado da nuvem Firebase.
- **Fase:** uso real pelo usuário, que pede correções pontuais; a nuvem é manual por botão.

## 8. O projeto (referência)

### 8.1 Visão geral


App Android (Flutter) para **anotar ideias** em projetos, com listas numeradas, checkboxes, links, comentários, temas e backup.

- **Nome do app (exibido):** Taskix (título ao lado do logo na tela inicial,
  rótulo do launcher `android:label`, e `MaterialApp.title`). O código/pacote
  ainda usa o identificador antigo `adm_projetos` (não renomeado — só o nome
  visível mudou de "ADM-projetos" para "Taskix" na V0.1.42).
- **Pacote Android:** `com.admprojetos.adm_projetos`
- **Flutter:** 3.44.7 (stable) — `pubspec.yaml`: SDK `^3.12.2`
- **Repositório:** `viniciostristao1/adm-projetos` (PÚBLICO — repositórios
  públicos têm minutos de GitHub Actions ilimitados; o CI publica o APK na
  release `v0.1.0`)
- **Release APK:** `https://github.com/viniciostristao1/adm-projetos/releases/tag/v0.1.0`

### 8.2 Estrutura de arquivos (apenas `lib/`)


```
lib/
├── main.dart            # Entry point + temas (Azul/Escuro/Dark Game/Bege/Terracota/Ônix) — abre no HomeShell
├── home_shell.dart      # HomeShell (V0.1.173): barra inferior FLUTUANTE Projetos·Muse·Estudos (IndexedStack); aba Estudos embute o ProjetoScreen
├── muse_blob.dart       # MuseBlob: rosto da Muse (IMAGEM em assets/muse/, V0.1.178) — personagem rosa; o ANEL neon muda por tema (asset escolhido via AppCores); FORA de lib/chat/ (barra usa sem puxar o chat)
├── models.dart          # Nota, Projeto — serialização JSON
├── storage.dart         # Persistência local (singleton Storage) + exportarJson/substituir + recentes (últimos abertos) + backup .bak
├── tema.dart            # TemaController (ChangeNotifier) + enums Modo, ModoFonte e Densidade + corFoco/corProximos (cores das seções FOCO/PRÓXIMOS)
├── cores.dart           # AppCores (ThemeExtension) — 8 cores/tema
├── projetos_screen.dart # Tela principal: lista de projetos + busca + backup (export/import)
├── projeto_screen.dart  # Tela de 1 projeto: abas Tarefas/Ideias + _CaixaNota
├── pdf_export.dart      # Gera PDF do projeto inteiro e compartilha (printing)
├── ocr.dart             # extrairTextoDeImagem(): galeria + ML Kit (OCR local)
├── editor.dart          # Utilitários: copiarTexto, mostrarAviso(Acao), capitalizarInicial,
│                        #   proximoNumeroLista, LinhasNumeradas, maiusculaAposItem,
│                        #   HistoricoTexto (undo), BuscaController (destaque de busca)
├── barra_config.dart    # enum Ferramenta + BarraController (ORDEM dos botões da barra da
│                        #   caixinha, persistida) + OrdemBarraScreen (tela de reordenar)
├── caixa3d.dart         # Widget simples: Container com cor sólida + borderRadius
├── seguranca.dart       # hashSenha/gerarSalt (SHA-256 salgado) — tranca de projeto (V0.1.93)
├── sync_service.dart    # SyncService (Firebase Firestore) — nuvem 100% MANUAL (por botão)
├── lembretes.dart       # LembretesService (flutter_local_notifications) — lembretes rápidos
│                        #   com notificação local do Android (item 5, V0.1.54)
├── versao.dart          # GERADO pelo CI a partir do `version:` do pubspec.yaml
│                        # (`dart tool/gerar_versao.dart`) — NÃO editar à mão (ver §4)
├── voz_config.dart      # VozController (velocidade 0.85–1.25 + voz dii/faber,
│                        # `voz_velocidade_v1`/`voz_id_v1`) — seção "Voz da Muse"
│                        # nas Configurações; "Fala devagar" por conversa (menu ⋮
│                        # da Muse, `Conversa.falaDevagar` soma +0.16)
└── push_tempo.dart      # PUSH da previsão do tempo (6:15) via FCM (V0.1.218) — o
                         # alarme LOCAL das 6:15 não dispara em alguns Androids
                         # (bug do caminho local; lembretes comuns funcionam). FCM
                         # do servidor ignora Doze/OEM: cria o canal `tempo_push_v1`,
                         # pega o token (firebase_messaging) e POSTa em
                         # `/registrar_push`; em 1º plano mostra notificação local.
                         # Servidor enviava às 6:15 (cron `enviar_tempo_push.py` no
                         # proxy); desligado desde 2026-12-10 a pedido do dono: a
                         # linha está comentada no crontab do usuário `taskix`
                         # (religar = tirar o comentário, só com "pode executar").
                         # O código segue no app e no servidor. Alarme local
                         # (lembretes.dart/refresh_madrugada) fica como RESERVA.
                         # Chamado no main() (fire-and-forget).
```

### 8.3 Modelos de dados


#### Nota (`models.dart`)
| Campo | Tipo | JSON key |
|---|---|---|
| `id` | `String` | `id` |
| `texto` | `String` | `texto` |
| `concluida` | `bool` | `concluida` |
| `minimizada` | `bool` | `minimizada` (omisso se false; ausente = false — V0.1.86) |
| `comentario` | `String?` | `comentario` (omisso se null) |
| `links` | `List<NotaLink>` | `links` (`url` + `titulo` opcional — título do YouTube) |

#### Projeto (`models.dart`)
| Campo | Tipo | JSON key |
|---|---|---|
| `id` | `String` | `id` |
| `nome` | `String` | `nome` |
| `tarefas` | `List<Nota>` | `tarefas` |
| `futuro` | `List<Nota>` | `futuro` |
| `emAndamento` | `bool` | `emAndamento` (✓ verde no cartão da lista) |
| `cor` | `String?` | `cor` (nome em `mapaCoresPasta`; dirige as seções FOCO/PRÓXIMOS) |
| `senhaHash` | `String?` | `senhaHash` (V0.1.93 — SHA-256 salgado; omisso se null) |
| `senhaSalt` | `String?` | `senhaSalt` (V0.1.93 — salt do hash; omisso se null) |

> **Backward compat:** `fromJson` migra chave antiga `notas` → `tarefas`.
> `senhaHash`/`senhaSalt` ausentes = projeto sem senha (`temSenha` false).

### 8.4 Sistema de temas


#### Modo (enum em `tema.dart`)
`azul`, `escuro`, `neumB` (Dark Game), `bege`, `claude` (rótulo **Terracota**),
`onix` (**Ônix**), `luz` (rótulo **Claro**) — **7 temas** (estilo inspirado no app
Calis Timer: azul = navy plano com accent azul; bege = claro com as cores do tema
madeira — tons amadeirados com accent laranja-marrom). **Bege e Claro** são os
claros (rodam em `ThemeMode.light`); os demais são escuros. `claude` é o tema
terminal (rótulo **Terracota** desde V0.1.64; `name` do enum segue `claude`):
preto-quente #0C0C0D, borda 1px #2A2A2B, acento terracota #D97757, fonte
JetBrains Mono. `onix` é o tema estilo ChatGPT: preto liso #0D0D0D, texto branco
#ECECEC, verde discreto #19C37D só no accent, fonte sem serifa padrão. **`luz`
(Claro, V0.1.174)** é o visual dos mockups de redesenho: fundo cinza-claro FRIO
(#EEF1F6→#E6EBF2), cartões/caixinhas BRANCOS que flutuam com sombra suave, texto
quase-preto #121418, acento AZUL #2E6BFF, fonte sem serifa padrão. ⚠️ `name` do
enum é **`luz`** (não `claro`): `claro` é nome LEGADO migrado p/ `azul` na carga
(`TemaController.carregar`) — reaproveitá-lo faria o tema novo cair na migração.

- **Home "sem caixa" (Bege e Ônix):** na tela principal as pastas de projeto
  ficam LISAS (sem cartão nem borda — `semCaixa` no item da lista e nos
  recentes). No Bege, o fundo da home usa a cor da caixinha (#E0D1B9, "bege
  queimado") via `Scaffold.backgroundColor`; no Ônix o fundo já é o preto do
  tema. Os demais temas mantêm o cartão com borda.

- `themeFlutter`: light para `bege`; dark para os demais.
- Seletor de tema na engrenagem: `ChoiceChip` para cada `Modo` (usa `Modo.rotulo`).
- **Migração de temas antigos** (`TemaController.carregar`): `claro` → `azul`;
  `espresso`/`bege`/`begeNeum` → `bege`; padrão (sem preferência) = `azul`.

#### Claude Code (claude)
- Plano (sem sombras, `neumorfico: false`): cartões com borda de 1px
  `#2A2A2B`, cantos 10px, FAB terracota `#D97757` com ícone escuro.
- Fonte **JetBrains Mono** (Regular/Medium/Bold, assets locais) aplicada via
  `ThemeData.fontFamily` em `_temaClaude()` — vale para todo o app (a caixinha
  herda via `_estiloCampo`, que usa `textTheme.bodyMedium.fontFamily`).
- `projetoScreen`: no tema Claude o cartão de projeto vira "linha" — borda
  de 1px, e o projeto em andamento ganha uma **barra terracota de 3px à
  esquerda** com o "v" terracota (em vez de verde); bolinhas invisíveis com
  ícones apagados (alpha 0.45); nome em mono.
- Barra de ferramentas da caixinha no Claude: tom intermediário
  (`barraFerramentas` `#111213`) entre a caixinha (`#161617`) e o fundo
  (`#0C0C0D`).

#### Dark Neumorphism (neumB)
- `AppCores.neumorfico == true` habilita superfícies em relevo (luz ↗ superior
  esquerda, sombra dupla difusa, SEM linhas/bordas — o highlight vem do brilho
  difuso).
- `Caixa3D` renderiza gradiente (`notaInicio`→`notaFim`, ou `corInicio`/
  `corFim` quando passados — ex.: cartões de projeto usam `projetoCard`→
  `projetoCardFim`); as cores das sombras/luz vêm de `sombraForte`,
  `sombraFraca`, `brilho` e `bordaLuz` (por paleta).
- Barra de ferramentas: usa gradiente próprio (`barraFerramentas`→
  `barraFerramentasFim`) quando difere da superfície;
  senão segue o gradiente da superfície.
- `BotaoNeum` (caixa3d.dart): botão interativo com estado pressionado (inset
  simulado por gradiente) e `selecionado` (tint do acento).
- `Fundo` (caixa3d.dart): gradiente radial (`fundoInicio`→`fundoFim`) aplicado
  POR TELA, dentro da rota — durante o gesto de voltar, o fundo participa do
  fade junto com o conteúdo (evita efeito "fantasma" da rota anterior).
- Fonte: **Manrope** (variável, asset local) — só nos temas neumórficos.
- FAB: cor `fab` (acento) com elevação 8; abas com indicador "pill" do acento.
- Texto da interface (títulos/abas/chips): `textoUI` — separado de
  `projetoTxt` (texto DENTRO dos cartões) para os temas em que o cartão tem
  cor própria.

#### AppCores (ThemeExtension em `cores.dart`)
8 campos de cor por tema + 3 novos:

| Campo | Uso |
|---|---|
| `notaInicio` | Cor inicial da superfície (A/B: gradiente topo-esquerda) |
| `notaFim` | Cor final da superfície (A/B: gradiente baixo-direita) |
| `notaBorda` | Borda da caixinha (não usada no layout) |
| `projetoCard` | Fundo do cartão de projeto na lista principal |
| `projetoTxt` | Cor do texto no cartão de projeto |
| `fab` | Cor de fundo do FAB (botão `+`) |
| `fabIcone` | Cor do ícone no FAB |
| `barraFerramentas` | Cor da barra de ícones no topo de cada caixinha |
| `neumorfico` | bool — ativa relevo neumórfico (Dark Game) |
| `fundoInicio` / `fundoFim` | Gradiente do fundo do app |
| `sombraForte` / `sombraFraca` | Sombras duplas difusas (cores por tema) |
| `brilho` | Luz refletida no canto superior esquerdo |
| `bordaLuz` | Highlight de 1px (topo/esquerda) |
| `projetoCardFim` | Ponta escura do gradiente do cartão de projeto |
| `barraFerramentasFim` | Ponta escura do gradiente da barra de ferramentas |
| `textoUI` | Texto da interface (títulos, abas, chips) |

#### Valores por tema

**Azul** (plano, estilo Calis Timer — navy + accent azul):
| Campo | Hex |
|---|---|
| `notaInicio` / `notaFim` | `#121A2E` / `#1B2540` |
| `notaBorda` | `#14FFFFFF` |
| `projetoCard` / `projetoCardFim` | `#121A2E` / `#0A0F1C` |
| `projetoTxt` | `#EAF0FB` |
| `fab` / `fabIcone` | `#3B82F6` / `#F2F7FF` |
| `barraFerramentas` / `barraFerramentasFim` | `#1B2540` / `#121A2E` |
| `fundoInicio` / `fundoFim` | `#0A0F1C` / `#070B14` |
| `textoUI` | `#EAF0FB` |

**Escuro:**
| Campo | Hex |
|---|---|
| `notaInicio` / `notaFim` | `#252525` / `#252525` |
| `notaBorda` | `#33FFFFFF` |
| `projetoCard` | `#000000` |
| `projetoTxt` | `#FFFFFF` |
| `fab` / `fabIcone` | `#D48000` / `#1A0E00` |
| `barraFerramentas` | `#1A1A1A` |

**Dark Game (neumB)** — neumórfico:
| Campo | Hex |
|---|---|
| `notaInicio` / `notaFim` | `#1B1D20` / `#111315` |
| `projetoCard` / `projetoCardFim` | `#1B1D20` / `#111315` |
| `projetoTxt` | `#EDEFF1` |
| `fab` / `fabIcone` | `#9AA4AE` / `#0D1012` |
| `barraFerramentas` / `barraFerramentasFim` | `#111315` / `#111315` |
| `fundoInicio` / `fundoFim` | `#121517` / `#0A0C0D` |
| sombras | `sombraForte #C0000000`, `sombraFraca #80000000`, `brilho #08FFFFFF`, `bordaLuz #10FFFFFF` |
| `textoUI` | `#EDEFF1` |

**Bege** — plano, estilo Calis Timer (madeira claro + accent laranja).
As PASTAS de projeto usam `projetoCard` = `#E0D1B9`, a MESMA cor das
caixinhas (os temas planos renderizam o cartão do projeto com essa cor):
| Campo | Hex |
|---|---|
| `notaInicio` / `notaFim` | `#E0D1B9` / `#CBB897` |
| `notaBorda` | `#14000000` |
| `projetoCard` / `projetoCardFim` | `#E0D1B9` / `#D8C7AC` |
| `projetoTxt` | `#382E20` |
| `fab` / `fabIcone` | `#B5652E` / `#FFF3E7` |
| `barraFerramentas` / `barraFerramentasFim` | `#CBB897` / `#CBB897` |
| `fundoInicio` / `fundoFim` | `#F2E8D6` / `#EADFC8` |
| `textoUI` | `#382E20` |

**Claude Code** — plano, estilo terminal (preto-quente + terracota + mono):
| Campo | Hex |
|---|---|
| `notaInicio` / `notaFim` | `#1E1E20` / `#1E1E20` (interior da caixinha — clareado na V0.1.42, era `#161617`) |
| `notaBorda` | `#FF2A2A2B` (borda de 1px dos cartões) |
| `projetoCard` / `projetoCardFim` | `#161617` / `#161617` (cartão de projeto na tela inicial — NÃO clareado) |
| `projetoTxt` | `#F0EEE9` |
| `fab` / `fabIcone` | `#D97757` / `#120806` |
| `barraFerramentas` / `barraFerramentasFim` | `#18181A` / `#18181A` (barra da caixinha — clareada na V0.1.42, era `#111213`) |
| `fundoInicio` / `fundoFim` | `#0C0C0D` / `#0C0C0D` |
| `textoUI` | `#F0EEE9` |

> **V0.1.42:** a pedido do usuário, o interior da caixinha e a barra de
> ferramentas ficaram "um pouquinho mais claros", cada um em separado,
> mantendo a hierarquia: barra (`#18181A`) mais escura que o interior
> (`#1E1E20`), e o fundo (`#0C0C0D`) o mais escuro de todos. Só no tema Claude.

- **Cartão de projeto (linha):** borda 1px `#2A2A2B` (usa `notaBorda`), cantos
  10px; em andamento = barra esquerda de 3px `#D97757` + "v" terracota
  (`corCheckAndamento = app.fab`); bolinhas invisíveis, ícones com alpha 0.45.
- **Barra superior:** fundo `#0C0C0D` igual ao da página; tabs com label
  terracota.

- **Barra superior** (página principal e projeto) no Bege: `#E0D1B9` (a
  mesma cor do interior das caixinhas) — `appBarColor` no `_temaClaroCalis`.
- **Fundo do Bege** (página principal e dentro do projeto): bege CLARO
  `#F2E8D6` — pastas e caixinhas (`#E0D1B9`) ficam escuras sobre ele.
- **Check "em andamento" das pastas** no Bege: bolinha PRETA com "v" bege
  (`app.notaInicio`) quando marcado, igual ao quadradinho dentro das
  caixinhas.

### 8.5 Fluxo de telas


> **V0.1.173 — HomeShell + barra flutuante:** o app abre no `HomeShell`
> (`lib/home_shell.dart`), com uma **barra inferior FLUTUANTE** de 3 destinos —
> **Projetos** (a `ProjetosScreen` abaixo) · **Muse** (centro → `ConversasScreen`,
> a LISTA de conversas) · **Estudos** (o projeto reservado "Estudos" embutido em
> modo pastas). Abrir um projeto ou uma conversa empilha uma rota CHEIA (a barra
> some); o voltar traz a barra. A antiga **prateleira** de acessos rápidos e a
> função **Recentes** foram REMOVIDAS.

```
ProjetosScreen (lista de projetos — aba 1 do HomeShell)
  ├─ FAB [+] → criar projeto
  ├─ 🔔 (à ESQUERDA da lupa) → folha "Lembrete rápido": escrever + tocar num
  │       tempo (30 min · 2 h · 4 h · 24 h · Outro…) agenda uma NOTIFICAÇÃO
  │       local do Android; lista os agendados com X p/ cancelar (item 5,
  │       V0.1.54). Detalhe em §8.6 "Lembretes".
  ├─ 🔍 → busca GLOBAL (projetos por nome + conteúdo das caixinhas em
  │       Tarefas/Ideias); tocar num resultado abre a caixinha
  │   (ACESSOS RÁPIDOS / prateleira RECENTES·ASSISTENTE·ESTUDOS REMOVIDOS na
  │    V0.1.173 — navegação migrou p/ a barra flutuante do HomeShell; Muse e
  │    Estudos viraram abas.)
  ├─ SEÇÕES (V0.1.46; FOCO/PRÓXIMOS por cor em V0.1.94): a lista vira seções
  │    quando há ≥1 projeto em FOCO, EM ANDAMENTO ou PRÓXIMOS. Ordem por
  │    PRIORIDADE: "FOCO · N" → "EM ANDAMENTO · N" → "PRÓXIMOS · N" →
  │    "OUTROS · N". Arrastar só move DENTRO da seção (_reordenarComSecoes). A
  │    montagem das seções e a classificação são ÚNICAS e compartilhadas entre
  │    exibição e reorder: `_linhasComSecoes(projetos)` (sequência
  │    cabeçalho+Projetos, ou null = lista plana), `_secaoDoProjeto(p)` (índice
  │    0=FOCO/1=ANDAMENTO/2=PRÓXIMOS/3=OUTROS) e `_grupoDoProjeto(alvo)`.
  │    ⭐ FOCO e PRÓXIMOS são dirigidos pela COR da pasta (configurável em
  │    Configurações → "Foco e Próximos"; padrão foco=amarelo, próximos=verde;
  │    "nenhuma" desliga). **FOCO vence** (checado 1º, mesmo que o projeto
  │    também esteja "em andamento"). As duas cores NUNCA podem ser iguais (a
  │    de um grupo fica bloqueada no seletor do outro). Cabeçalhos FOCO/PRÓXIMOS
  │    pintados com a própria cor; FOCO um tiquinho maior (destaque).
  │    ⚠️ REORDER via `onReorderItem` (Flutter 3.44.7 deprecou `onReorder`):
  │    o callback JÁ entrega `newIndex` ajustado para o item removido — NÃO
  │    aplicar `if (newIndex > oldIndex) newIndex--`. Fazer isso ajustava
  │    DUAS vezes e todo arraste PARA BAIXO virava no-op (a pasta voltava ao
  │    lugar; só subir funcionava). Bug em V0.1.46→V0.1.67, corrigido em
  │    V0.1.68.
  │    ⚠️⚠️ 2ª CAUSA (V0.1.69): NÃO rejeitar por `if (newIndex > fim) return`.
  │    O cartão (60px) é mais ALTO que o cabeçalho da próxima seção (30px);
  │    ao soltar no FIM da seção o SDK devolve o índice DO CABEÇALHO seguinte
  │    (fora de [ini,fim]) e o return fazia a pasta VOLTAR. Como EM ANDAMENTO
  │    é seguida por um cabeçalho, TODO reorder dentro dela travava; OUTROS
  │    (última seção, sem cabeçalho depois) funcionava — esse era o "padrão"
  │    do usuário. Fix: deixar o `dest = (newIndex-ini).clamp(0, len)` cuidar
  │    (arrastar além gruda na BORDA da própria seção, nunca sai dela).
  │    Teste real de arraste: `test/reorder_secoes_test.dart`.
  │    ⚠️⚠️⚠️ CAUSA RAIZ (V0.1.70) — a que realmente resolveu: `_projetos` é a
  │    MESMA referência da lista interna do Storage (carregar() a devolve e a
  │    tela faz `_projetos = p`). `_reordenarComSecoes` fazia `_projetos = [..]`
  │    (REATRIBUÍA p/ lista nova) → quebrava o vínculo → `salvar()` gravava a
  │    ordem ANTIGA do Storage e o `notifyListeners()`→`_aoMudarStorage`
  │    reapontava `_projetos` p/ a interna (antiga) = a pasta VOLTAVA. Sintoma
  │    do usuário: com 1 projeto EM ANDAMENTO, as pastas de OUTROS "não saíam
  │    do lugar". Só quebrava com seções porque o `_reordenar` (lista plana) já
  │    MUTA no lugar (removeAt/insert). FIX: `_projetos..clear()..addAll(nova)`
  │    (mutar no lugar, preservar a referência). Regra geral: reorder/edição
  │    NUNCA reatribui `_projetos`; muta no lugar. Só carregar() da Storage
  │    pode (re)apontar. Teste do widget real: `test/reorder_real_screen_test.dart`.
  ├─ Card → ProjetoScreen (projeto aberto)
  │    ├─ Tab "Tarefas" → ReorderableListView de _CaixaNota
  │    ├─ Tab "Ideias" → idem
  │    ├─ 🔍 (ao lado das abas) → busca na aba ativa (texto + comentário)
  │    │     — o termo buscado fica GRIFADO (marcador amarelo) nas caixinhas
  │    ├─ ✔ caixinha marcada/desmarcada como feita → ESPELHA o projeto:
  │    │     marcou = "em andamento"; desmarcou = sai do andamento.
  │    │     E o inverso: DESMARCAR no cartão do projeto desmarca as
  │    │     caixinhas feitas lá dentro (V0.1.47/49/50)
  │    └─ PDF → gera PDF do projeto inteiro e compartilha
  └─ ⚙️ → ConfigSheet (V0.1.51: seções EXPANSÍVEIS — toca na seção e ela
       abre com as opções; cada uma mostra o valor atual no subtítulo: Tema,
       Tamanho da fonte, Densidade, Projetos em aberto (V0.1.92 — escolhe a
       cores das seções FOCO/PRÓXIMOS), Barra de ferramentas, Backup, Nuvem;
       V0.1.52: NENHUMA seção abre sozinha — a Tema, que ficava aberta, agora
       também nasce fechada; V0.1.54: a folha abre com `isScrollControlled` e
       até 90% da altura da tela — antes ficava baixa e a seção Nuvem, ao
       expandir, caía fora do visível e a rolagem apertava)
```

> **Densidade (V0.1.46):** `Densidade` (Confortável/Compacto) no `TemaController`
> (SharedPreferences `densidade_v1`). Compacto aproxima: cartões da lista
> (bottom 5 vs 10), cabeçalhos, os acessos rápidos (altura 58 vs 68) e as
> caixinhas do projeto (bottom 5 vs 10, padding inferior da lista menor).
> Seletor nas Configurações (SegmentedButton).

> **ConfigSheet fecha arrastando para baixo (V0.1.42):** o
> `showModalBottomSheet` usa `showDragHandle: true` — a alça no topo virou um
> alvo de arraste CONFIÁVEL. Antes o `SingleChildScrollView` do conteúdo
> engolia o gesto e só dava para sair pelo botão "voltar" do Android. A alça
> decorativa manual foi removida (agora vem do próprio showDragHandle).

#### Barra de navegação flutuante (`HomeShell`) — V0.1.173
Substituiu a prateleira de acessos rápidos (`_AcessosRapidos`, V0.1.110) E a
função **Recentes**. O app abre no `HomeShell` (`lib/home_shell.dart`): uma barra
inferior com **contorno próprio** (flutua, não cola no fundo; sombra nos temas
com relevo, borda 1px nos planos Terracota/Ônix) sobre um `IndexedStack`.
- **Projetos** → `ProjetosScreen` (lista; sem a prateleira do topo). Abrir um
  projeto empilha `ProjetoScreen` em rota cheia (barra some; volta ao voltar).
- **Muse** (centro, com o `MuseBlob`) → `ConversasScreen` (LISTA de conversas,
  V0.1.173) — só com `ChatConfig.habilitado`. Tocar numa conversa abre o
  `ChatScreen`; o voltar ← do chat retorna À LISTA. "Nova conversa" (✎) começa uma
  limpa (`ChatScreen(iniciarNova: true)`).
- **Estudos** → o projeto reservado "Estudos" (cria se não existir) EMBUTIDO
  (`ProjetoScreen(embutido: true, modoPastasInicial: true)`): nunca sai da rota
  (voltar na pasta→grade; na grade→troca p/ a aba Projetos via `onVoltarNaRaiz`),
  "Excluir" some. É onde o usuário cola trechos da Muse / resumos (a Muse tem
  "Salvar nos Estudos" como BOTÃO na bolha → `Storage.adicionarNotaEmProjeto`).
- Voltar do sistema: fora de Projetos, volta p/ Projetos; nela, sai do app
  (PopScope do shell; a aba Estudos trata o seu próprio voltar).
- Rastreio de "recentes" em `Storage` (`registrarAbertura`/`recentesIds`) ainda
  existe (sem UI que dependa; `_recarregarRecentes` virou no-op) — pode voltar a
  ter uso futuro sem migração.

#### Barra de ferramentas da caixinha (`_CaixaNota`)

Barra com rolagem horizontal (o pino de arrastar fica fixo à esquerda). A
**ORDEM dos botões é configurável** pelo usuário (Configurações → "Barra de
ferramentas das caixinhas" → "Mudar ordem dos botões", que abre a
`OrdemBarraScreen`) e vale para TODAS as caixinhas. A ordem é guardada por
`BarraController` (SharedPreferences `barra_ordem_v1`); a barra se reconstrói
via `ListenableBuilder(listenable: barraController)`. Cada botão é desenhado
por `_botaoFerramenta(Ferramenta, onBarra)` — a `Ferramenta.numerar` só existe
na aba Tarefas (retorna null nas Ideias). Ferramentas novas entram no FIM da
ordem salva de quem já usava o app. Ordem PADRÃO (esquerda→direita, após o pino):

1. `copy_all_outlined` (copiar — botão mais usado, vem primeiro)
2. `undo` (desfazer apagar — volta o texto apagado de uma vez)
3. `check_box` / `check_box_outline_blank` (to-do da caixinha: marcar como feito)
4. `format_list_numbered` / `format_align_justify` (numeração — **só em Tarefas**)
5. `checklist` (inserir item de to-do "☐ ")
6. `arrow_downward` / `arrow_upward` (mover para a outra aba)
7. `unfold_more` (topo/pé do texto)
8. `add_link` (link — até 3, cada um com título de vídeo)
9. `image_outlined` (Ler texto de imagem — OCR, insere na posição do cursor)
10. `chat_bubble` / `chat_bubble_outline` (comentário inline)
11. `edit_outlined` (focar no fim)
12. `format_align_center` (centralizar a LINHA da seleção — insere espaços
    no início calculados pela largura real do texto, pois o TextField não
    suporta alinhamento por linha; a palavra fica centralizada NA MESMA
    linha; desfazer reverte; sem seleção mostra aviso)
13. `more_horiz` "•••" (minimizar a caixinha — ESCONDE a barra e deixa só
    as 3 primeiras linhas, com os botões copiar e "•••" no fim da 3ª;
    V0.1.86/V0.1.89)
14. `cleaning_services` (limpar)
15. `delete_outline` (excluir, vermelho)

### 8.6 Comportamentos específicos

O que vale hoje; a história versão a versão está no [`CHANGELOG.md`](CHANGELOG.md).


#### Lista numerada
- **Tarefas:** ao pressionar Enter, se a linha anterior é numerada, insere `"N- "` automaticamente.
- O botão de numeração **alterna o número da linha do cursor**: remove o `"N- "` se existir, ou adiciona o próximo número. Não insere linhas novas (quem cria linha é o Enter).
- **Ideias:** sem numeração automática, sem botão de lista.
- Nova caixinha em Tarefas inicia com `"1- "`; Ideias inicia vazio.

#### Itens de to-do (quadradinhos ☐/☑)
- Botão `checklist` **converte a LINHA DO CURSOR** em item de to-do (ou remove
  o quadradinho se a linha já for um item) — funciona em qualquer linha, como
  o botão de numeração. Não cria mais linha no fim do texto.
- ⚠️ **`_linhaDoCursor` fica EXATAMENTE na linha do cursor (V0.1.42)**, mesmo
  que ela esteja vazia. Antes havia um "recuo" que voltava para a última linha
  COM conteúdo quando a linha do cursor era vazia — isso quebrava criar um
  to-do (ou numerar) numa 2ª linha em branco: o marcador ia parar na 1ª linha
  e o cursor também (bug relatado). Vale para `_inserirTodo` e `_alternarNumero`.
- O Enter continua com `"☐ "` nas linhas seguintes (via `LinhasNumeradas`) —
  inclusive depois de uma linha JÁ MARCADA (`☑`), para o checkbox da próxima
  linha sempre nascer desmarcado.
- Os quadradinhos usam `\uFE0E` (VS15) para forçar a apresentação em TEXTO —
  sem isso alguns celulares desenham ☐/☑ como emoji colorido. O VS15 é
  garantido em 3 pontos: ao converter com o botão `checklist`, ao tocar no
  quadradinho (`_toqueTexto` sempre grava `☑\uFE0E`/`☐\uFE0E` e descarta um
  VS15 perdido) e ao CARREGAR dados (`Nota.normalizarTodos` em `fromJson`
  corrige textos salvos antes do VS15).
- ⚠️ Além do VS15, o app embute um subset da **Noto Sans Symbols 2** (só os
  glifos ☐/☑/☒, `assets/fonts/NotoSansSymbols2-Regular.ttf`, ~2KB, OFL) e o
  usa como `fontFamilyFallback` no estilo do texto (campo e comentário):
  a fonte do app (Manrope/Roboto) NÃO tem esses glifos, então sem o subset
  alguns aparelhos caíam na fonte de emoji e o ☑ virava ✅ verde (VS15 não
  adianta se nenhuma fonte de texto do sistema tiver o glifo).
- O estilo do texto é montado em `build` (`_estiloCampo`: fonte do tema +
  fallback + fontSize/height) e REUSADO no hit-test (`_toqueTexto`) — assim
  as métricas do `TextPainter` batem com o texto renderizado.
- ⚠️ **Quadradinho maior REVERTIDO (V0.1.52 → V0.1.53):** a tentativa de
  ampliar os glifos ☐/☑ via `BuscaController.buildTextSpan` (fontSize×1.3,
  height compensado, faixa de toque 48px) quebrou a digitação nas linhas de
  to-do no aparelho do usuário (Enter duplicava texto, palavra gigante na
  2ª linha). REVERTIDO ao código original — o `buildTextSpan` voltou a só
  cuidar do destaque de busca e a faixa de toque voltou a 40px. NÃO re-aplicar.
- ⚠️ **V0.1.54 — tentado de novo e o USUÁRIO OPTOU POR MANTER como está:** a
  mesma família (aumentar o ☐/☑ no `buildTextSpan`, agora com
  `strutStyle`/`forceStrutHeight` p/ travar a linha) passa em teste headless MAS
  o teste NÃO exercita o IME/composição do GBoard — que é justamente o que
  quebrou na V0.1.52. Apresentado ao usuário; ele escolheu NÃO mexer no tamanho.
  Se um dia voltar ao assunto, a única rota segura discutida é: só aumentar o ☐
  quando a caixinha NÃO está focada (sem IME ativo) e voltar ao normal ao
  editar. NÃO reaplicar a versão "sempre maior".
- **Tocar no quadradinho** (faixa esquerda de ~40px de uma linha ☐/☑) alterna
  marcado/desmarcado — hit-test com `TextPainter` no `_toqueTexto`, detectado
  por `Listener` (eventos crus, sem disputa de gestos com o campo de texto).

#### Voltar de outro app com o cursor
- **Reabertura do teclado (V0.1.38; refinada V0.1.54; robusta V0.1.83):** se a
  caixinha estava sendo editada ao SAIR do app (`_tinhaFocoAoParar`, gravado em
  `inactive`/`paused`/`hidden`), ao voltar (`resumed`) recriamos a conexão de
  entrada com escada verificada 220/520/900ms: a cada tick, só chama
  `TextInput.show` (e `requestFocus` só se o foco foi perdido) se
  `viewInsets.bottom == 0`; se já `> 0`, não mexe. Cancelável por `Timer`
  (`_reabrirTimer`) e por `didChangeAppLifecycleState` ao sair. O texto e o
  cursor ficam intactos (o controlador preserva a seleção).
- ⚠️ **V0.1.83 (fix "subiu e baixou" no desbloqueio facial):** `didChangeMetrics`
  suprime o `unfocus` imediato enquanto `_retomando == true` (janela da escada
  acima). Antes, um `bottom >0 → 0` atrasado do desbloqueio chegava já com o
  app `resumed` e soltava o foco no meio da reabertura → teclado caía no
  instante em que subia; o 2º tick reabria (flicker). `_tinhaFocoAoParar` setado
  em `inactive` mesmo com o IME ainda aberto era o gatilho; agora `_retomando`
  blinda a transição e a escada só mexe se o IME estiver realmente fechado.
- ⚠️ **Histórico V0.1.54 (anti-flicker "sobe e desce"):** o `unfocus()`+
  `requestFocus()` passou a ser atômico dentro de `_reabrirTeclado` (antes o
  `unfocus` imediato no `resumed` e as duas reaberturas só chamavam
  `requestFocus`+`show` — o teclado subia/descia). A 2ª tentativa só disparava
  se a 1ª não reabriu (`somenteSeFechado`).
- O Android, ao sair do app, esconde o teclado e NÃO o reabre sozinho mesmo
  com o foco mantido — daí o bug intermitente "não consigo continuar
  digitando ao voltar", pior nas trocas rápidas.

#### Esconder o teclado (setinha para baixo) — solta o foco (V0.1.42)
- **Bug corrigido:** ao apertar a setinha do teclado para escondê-lo, ele
  "saía e voltava" (às vezes precisava insistir 2-3×), pior clicando no FIM de
  um texto. Causa: o Android some com o teclado mas o Flutter MANTÉM o foco na
  caixinha — aí qualquer reconstrução (ou a correção de maiúscula em debounce,
  que faz `_ctrl.value = …` num campo focado) REABRE o teclado.
- **Solução:** `didChangeMetrics` detecta o teclado FECHANDO (viewInsets.bottom
  `>0 → 0`) e, se a caixinha tem foco e o app está `resumed`, solta o foco.
  O cursor some e o teclado fica fora até tocar na caixinha de novo —
  comportamento padrão. `_insetBottomAnterior` rastreia a altura; é semeado ao
  GANHAR foco (`_aoMudarFoco`) para funcionar mesmo na troca entre caixinhas
  com o teclado já aberto.
- ⚠️ **`unfocus` IMEDIATO ao esconder (V0.1.63) — HISTÓRICO IMPORTANTE:**
  - V0.1.42: `unfocus()` imediato ao ver `bottom → 0`.
  - V0.1.54/57: virou DEBITADO (`Timer` 320ms) para não desligar o teclado num
    `bottom == 0` passageiro (troca de layout). **MAS** isso criou o bug de
    "minimizar 2-3× com o cursor no fim": o campo focado REABRE a conexão de
    teclado no frame seguinte → `bottom` volta a `>0` → o código cancelava o
    unfocus → nunca soltava. O usuário tinha de minimizar várias vezes.
  - **V0.1.63:** voltou a soltar o foco **IMEDIATAMENTE** no `bottom →
    0` (sem debounce) — sem foco, o teclado não reabre. Para não fechar o
    teclado numa troca de layout transitória, só solta quando **NÃO** há
    composição IME ativa (`_ctrl.value.composing.isCollapsed`) — ou seja, fora
    do meio de uma palavra (esconder o teclado normalmente confirma a
    composição, então o caso comum solta na hora). O `_fecharTecladoTimer` foi
    removido. Testes: `melhorias_test.dart` ("esconder o teclado solta o foco"
    + "teclado NÃO fecha durante composição IME"). **NÃO voltar a debouncear.**
  - **V0.1.83 (atual):** mantém o `unfocus` imediato, mas com janela
    `_retomando` (220–900ms pós-`resumed` com `_tinhaFocoAoParar`): `didChangeMetrics`
    ignora `bottom >0 → 0` durante a escada de reabertura, evitando a corrida
    com o `TextInput.show` do desbloqueio facial. Fora da janela, o
    comportamento do V0.1.63 segue igual. Testes: `melhorias_test.dart` (3 novos
    de V0.1.83: 0 atrasado não solta, reabertura mantém foco, após a janela volta
    a soltar).
- ⚠️ O guard `resumed` é essencial: ao SAIR para outro app o teclado também
  fecha, mas aí queremos PRESERVAR o foco para reabri-lo ao voltar (não brigar
  com `_reabrirTeclado`).
- ⚠️ **Maiúscula não reabre o teclado (V0.1.57):** a correção `maiusculaAposItem`
  (`_debounce`, 2s) fazia `_ctrl.value = …` num campo focado → reabria o teclado.
  Freio: o callback só age com o teclado À VISTA (`viewInsets.bottom > 0` e
  `_foco.hasFocus`); e `didChangeMetrics` cancela o `_debounce` ao esconder.

#### Caderno (caixinha longa)
- `maxLines: 24`; além disso o texto rola por dentro (Scrollbar). Botão
  `unfold_more` alterna o scroll interno entre topo e pé.
- **Cursor sempre acima do teclado E do "+" (V0.1.38):** o `TextField` usa
  `scrollPadding: fromLTRB(20, 20, 20, 108)`. Ao mover o cursor (a cada
  tecla), o Flutter rola a PÁGINA (a `ReorderableListView`, que o Scaffold já
  encolhe para cima do teclado com `resizeToAvoidBottomInset`) para deixar o
  cursor a ≥108px da borda inferior — folga do FAB (56 + 16). É o mecanismo
  NATIVO do Flutter para manter o cursor visível ao digitar.
- ⚠️ **Toda a antiga maquinaria de trava de altura por timers/medições foi
  REMOVIDA na V0.1.38** (`_alturaMaxima`, `_topoConhecido`, `_maxAlturaCaixa`,
  `_ajustarVisibilidade`, `_ajustarAltura`, `_agendarAltura`, `_agendarAjuste`,
  `_agendarAjusteInsets`, `_aoFocar`, `_timerVis`, `_timerInsets`,
  `_posExterna`, `_recemRetomado`, o `didChangeDependencies` e a `ConstrainedBox`).
  Motivo: enquanto a caixinha rola por DENTRO, o Flutter acha o cursor visível
  dentro dela e não rola a página — então o cursor sumia atrás do "+". As duas
  tentativas de encolher a caixinha por timer (V0.1.36/V0.1.37) eram frágeis e
  falhavam "muitas vezes"; essa maquinaria também era a origem histórica do
  "tremor" e do "cursor no meio". A rolagem da PÁGINA + `scrollPadding` resolve
  tudo isso sem timers nem medições.
- Sem `ConstrainedBox`, a altura da caixinha é limitada só por `maxLines: 24`.

#### Minimizar caixinha (botão "•••" — V0.1.86; revisado na V0.1.89)
- O botão `more_horiz` ("•••") da barra alterna minimizar/expandir. Minimizada,
  a caixinha **esconde a BARRA DE FERRAMENTAS** (V0.1.89 — pedido do usuário) e
  mostra só as **3 primeiras linhas** do texto; o resto do conteúdo continua
  intacto.
- **Fim da 3ª linha (V0.1.89):** em vez de reticências, dois botões — **copiar**
  (mesmo ícone `copy_all_outlined` da barra) e **"•••"** (expande de volta, com
  barra e todas as linhas). Implementados por `_BotaoPrevia` (compacto, cabe no
  fim de uma linha) dentro de `_previaMinimizada`.
- O texto é MEDIDO (`TextPainter` em `_textoPrevia`) e cortado numa fronteira
  de palavra para os botões caberem na 3ª linha **sem "…"** (o próprio "•••"
  sinaliza a continuação). O `Text.rich` mantém `maxLines: 3` + `ellipsis` só
  como rede de segurança da medição.
- Estado POR caixinha, salvo no modelo (`Nota.minimizada` — JSON backward-
  compatible: ausente = false; `toJson` omite quando false). É lembrado ao
  fechar o app e viaja em backup/nuvem.
- Na visão minimizada o `TextField` é substituído por uma prévia `Text.rich`
  (mesmo estilo/fonte do campo). Com busca ativa a caixinha é forçada a
  expandir, então o grifo nunca fica escondido. **Tocar na prévia expande.**
- Minimizada esconde o campo de comentário, mas os **títulos dos links**
  continuam visíveis (subcaixinha) — pedido do usuário.
- Com **busca ativa** a caixinha aparece EXPANDIDA (sem alterar o estado
  salvo): a ocorrência pode estar além da 3ª linha.
- Ferramentas que editam/focam o texto expandem antes de agir via
  `_garantirExpandida()` (desfazer, numerar, to-do, OCR, centralizar, limpar,
  editar) — senão a mudança aconteceria com o campo escondido.
- Ao minimizar/maximizar, `_guardarTudo()` derrama o texto da IME antes de
  esconder o campo (mesma proteção do resto do app).

#### Senha de projeto — tranca de conveniência (V0.1.93)
- Long-press no projeto → "Editar pasta" → "Proteger com senha" (pede +
  confirma) ou "Remover senha" (exige a senha atual). Guarda só salt + hash
  SHA-256 (`seguranca.dart`); **NÃO** criptografa o conteúdo.
- Abrir projeto trancado (`_abrirProjeto`/`_abrirNota`) passa por
  `_liberarAbertura`: pede a senha e compara o hash; errou/cancelou = não abre.
- Projeto trancado é EXCLUÍDO da busca de conteúdo (`_resultadosBusca` faz
  `if (p.temSenha) continue`); o NOME ainda pode aparecer (abrir por lá pede a
  senha). Cartão mostra 🔒 ao lado do nome.
- ⚠️ Por design, o backup/export e o "Copiar tudo" incluem TUDO (inclusive
  projetos trancados) — é o caminho de recuperação se a senha for esquecida
  (coerente com a REGRA DE OURO de nunca perder conteúdo).

#### Lembrete semanal de backup (V0.1.93)
- Configurações → Backup → "Lembrete semanal de backup" (toggle + dia + hora).
  `LembretesService.configurarBackupSemanal` agenda uma notificação RECORRENTE
  (`matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime`, id fixo
  `_idBackupSemanal = 900001`). Só NOTIFICA para você lembrar — NÃO faz backup
  sozinho (a nuvem segue 100% manual). Reagenda no `init()` se estiver ativo.

#### Atalho "Nova nota" ao segurar o ícone (V0.1.93)
- `quick_actions` registra o App Shortcut `nova_nota` em `_configurarAtalhos`
  (initState da home). Ao disparar, `_novaNotaRapida` abre o projeto "Notas
  rápidas" (cria se não existir) com `ProjetoScreen(adicionarAoAbrir: true)`,
  que no initState cria uma caixinha nova em Tarefas e foca nela. Funciona no
  cold start: recarrega `Storage` antes de criar/abrir.

#### Arrastar caixinha para a esquerda = excluir (V0.1.92)
- Cada caixinha da lista (`ReorderableListView` em `projeto_screen.dart`) é
  envolvida num `Dismissible` (`direction: endToStart`, fundo vermelho com
  lixeira) cujo `onDismissed` chama o `_excluir(aba, i)` já existente — ou
  seja, **com "Desfazer"** (SnackBar) e com o espelho de "em andamento".
- O `Dismissible` é o widget de TOPO do item e carrega a `ValueKey(nota.id)`
  (que o `ReorderableListView` exige). O reorder continua saindo do pino
  interno (`ReorderableDragStartListener`), então swipe (horizontal) e
  reordenar (pino) não brigam — mesmo arranjo já usado nos cartões de projeto
  da home (`_arrastavel`).

#### Desfazer (undo)
- **Botão `undo` na barra da caixinha:** desfaz o "movimento" anterior, em
  VÁRIOS níveis. Usa `HistoricoTexto` (editor.dart): guarda o texto ANTES de
  cada movimento. Um novo movimento (novo ponto de desfazer) começa quando:
  (1) é a 1ª mudança desde que a caixinha abriu, (2) houve uma PAUSA na edição
  (`pausaMs`, 600ms), ou (3) o SENTIDO mudou (digitar ↔ apagar). Assim tanto
  DIGITAR quanto APAGAR são desfazíveis, e o desfazer volta bloco a bloco (não
  tecla por tecla). ⚠️ Corrige o bug histórico em que digitar NÃO criava ponto
  de desfazer e o undo só voltava o último apagamento.
- A correção automática de maiúscula (feita direto no controlador, fora de
  `_mudou`) chama `_historico.sincronizar()` — alinha o estado atual SEM criar
  um passo de undo espúrio.
- Ações da barra (centralizar, numerar, item de to-do) empilham o estado
  ANTES de agir via `empilhar()` + `suprimir()` (o registro automático das
  mudanças intermediárias é suspenso durante a ação) — desfazer volta ao
  estado anterior, inclusive desfazendo a centralização.
- Excluir caixinha, excluir projeto e mover entre abas mostram aviso com **Desfazer** por 4s.
- ⚠️ **Excluir PROJETO (V0.1.65):** único caminho = `_excluirComUndo` (home) — sem
  diálogo, com **Desfazer**. Dois gatilhos: (1) **arrastar a pasta para a
  esquerda** na home (`Dismissible`/`_arrastavel`, envolve o cartão nos dois
  branches — neumórfico e plano); (2) botão **excluir DENTRO do projeto**
  (`projeto_screen`, na linha do nome, junto de PDF/Copiar) que CONFIRMA e devolve
  `'excluir'` no `Navigator.pop` → `_abrirProjeto`/`_abrirNota` chamam
  `_excluirComUndo`. O botão de excluir SAIU da linha da pasta na home.
- `mostrarAviso`/`mostrarAvisoAcao` (editor.dart) usam SnackBar **+ Timer** para forçar o fechamento mesmo com animações do sistema desativadas.

#### Backup em arquivo (exportar/importar)
- **Exportar:** gera `adm-projetos-backup-AAAA-MM-DD-hhmm.json` (mesmo JSON do Storage) e abre o menu de compartilhamento (`share_plus`).
- **Importar:** escolhe arquivo (`file_picker`), valida o JSON e pergunta: **Substituir tudo** ou **Somar ao que existe** (mescla por id).
- **Restaurar de texto colado (V0.1.58):** ⚙️ → Backup → "Restaurar de um texto
  colado" (`RestaurarTextoScreen`) → cola o texto do botão **"Copiar backup"**
  (ou um JSON) → `projetosDeBackupColado` (storage.dart) reconstrói e importa
  (Somar/Substituir). Ordem de tentativa: (0) bloco `###TASKIX-BACKUP-JSON###`
  no fim = restauração FIEL; (1) JSON puro; (2) texto legível — neste caso as
  **caixinhas são separadas por linha(s) em branco** (V0.1.60; checkbox/
  comentário/link só vêm no bloco JSON). Recuperação de emergência quando não há
  arquivo nem nuvem. Nasceu do incidente 2026-08-22 (perda de dados na
  reinstalação).

#### Backup automático (.bak) + snapshots + backup do Google (V0.1.42–45)
- **`.bak` no disco:** cada gravação (`salvar`/`marcarModificacaoEm`) guarda a
  versão ANTERIOR do `adm_projetos.json` em `adm_projetos.bak.json` (só quando
  o conteúdo muda). O `carregar()` RESTAURA do `.bak` se o principal estiver
  ausente, vazio ou corrompido (auto-cura — protege contra "apagou tudo" por
  escrita ruim; o .bak é o estado anterior bom). Se o principal existe e é um
  JSON válido vazio (usuário apagou de propósito), o `.bak` NÃO sobrepõe.
- **Snapshot por versão (V0.1.45):** ao ATUALIZAR o app (versão salva em
  SharedPreferences `ultima_versao_v1` ≠ `appVersao`), o arquivo como estava
  ANTES é copiado para `adm_projetos.json.v<versao>` ANTES de qualquer
  leitura/escrita (mantém as 5 mais recentes). Nenhuma versão nova sobrescreve
  os dados sem deixar a cópia anterior. A cadeia de restauração do
  `carregar()` é: principal → `.bak` → snapshots (mais novo primeiro).
- **Guarda anti-esvaziamento (V0.1.45):** `_gravar` BLOQUEIA gravações cuja
  lista fique VAZIA se o arquivo atual tem projetos — só a exclusão explícita
  do último projeto passa (`liberarEsvaziamento()` chamado em `_excluirComUndo`).
  Impede que um bug/versão nova "abra vazio e grave por cima".
- **Google Drive:** `AndroidManifest.xml` com `allowBackup="true"` +
  `fullBackupContent="@xml/backup_rules"` + `dataExtractionRules` — o Android
  sobe os dados do app para a conta Google e RESTAURA ao reinstalar.
  ⚠️ Antes da V0.1.42 o atributo não existia e, com targetSdk 36, o backup do
  Google ficava DESLIGADO por padrão (perda irreversível ao desinstalar).
- **⚠️ SharedPreferences EXCLUÍDAS do backup (V0.1.119) — NÃO re-incluir.** As
  duas regras de backup (`xml/backup_rules.xml` p/ Android ≤11 e
  `xml/data_extraction_rules.xml` p/ Android 12+) agora EXCLUEM
  `FlutterSharedPreferences.xml`; só os ARQUIVOS (projetos) continuam no backup.
  **Causa:** o histórico LOCAL da Muse (chat) vive nas SharedPreferences; o Auto
  Backup sobe um snapshot ~diário e, ao reinstalar/transferir/auto-restaurar, o
  Android RESTAURAVA um snapshot ANTIGO POR CIMA do local → as conversas de hoje
  sumiam e a "última" voltava para dias atrás (sintoma relatado: "última conversa
  é de 13/10"). O merge no app (V0.1.118) NÃO defende disso — o SO troca o
  arquivo inteiro embaixo. Trade-off aceito: tema/lembretes/barra deixam de ter
  backup na nuvem (locais e re-configuráveis); projetos ficam intactos (arquivos).
  Mesma família do incidente 2026-08-22 (desinstalar restaurava estado antigo).

#### Sincronização com a nuvem (Firebase) — 100% MANUAL (por botão)
- **`SyncService`** (sync_service.dart, ChangeNotifier): doc `usuarios/{uid}` no
  Firestore com `{dados: JSON, atualizadoEm: ms, email}`.
- ⚠️ **NADA sobe ou desce sozinho.** O app é SEMPRE local; a nuvem é só um
  backup opcional acionado por botão. Só existem duas operações, ambas manuais
  e disparadas nas Configurações (com nenhuma caixinha aberta):
  - **`enviarAgora()`** (botão "Enviar para a nuvem"): sobe o local. Seguro —
    apenas LÊ os projetos e envia; não toca na lista em memória.
  - **`baixarDaNuvem()`** (botão "Baixar da nuvem", com confirmação):
    `Storage.substituir()` pelos dados da nuvem.
- **Entrar com Google** só autentica e mostra o estado (`nuvemMaisNova` é apenas
  uma DICA, comparando `atualizadoEm` remoto vs local — nunca aplica sozinho).
- ⚠️ **Login NATIVO do Google (V0.1.61):** `entrarComGoogle` usa
  `google_sign_in` (`signIn` → `signInWithCredential`), NÃO mais
  `signInWithProvider(GoogleAuthProvider())`. O fluxo web "Generic IDP" dava
  `[firebase_auth/unknown] Failed to generate/retrieve public encryption key`
  mesmo com SHA-1 **e** SHA-256 registrados. O nativo usa o SHA-1 já registrado
  + `serverClientId` = web client (oauth_client type 3). `sair()` também faz
  `GoogleSignIn().signOut()`. Requer o provedor **Google habilitado** em
  Firebase Auth (senão dá `operation-not-allowed`, agora visível no dialog).
- 🐛 **Por que virou manual (regressão da perda de texto — V0.1.24):** o modo
  automático anterior aplicava a nuvem (inclusive o ECO do próprio envio) via
  `Storage.substituir()`, que TROCA os objetos do modelo por novos. Se isso
  acontecia enquanto o usuário digitava, a `_CaixaNota` aberta seguia gravando
  no objeto ANTIGO (descartado) → texto sumia e caixinha excluída "voltava".
  Salvar a cada tecla/foco/pausa NÃO resolvia (o defeito era a nuvem trocar os
  objetos por baixo dos dedos). Removidos: listener em tempo real
  (`snapshots()`), upload com debounce 3s e auto-apply no login.
- **`Storage`** é `ChangeNotifier` e guarda `atualizadoEm` no próprio arquivo;
  `marcarModificacaoEm(ms)` alinha o relógio após um envio.
- `ProjetosScreen` escuta o Storage e re-aponta a lista (sem cópia) após um
  "Baixar da nuvem".
- **Modo local (sem Firebase):** `main()` chama `Firebase.initializeApp()` em
  try/catch — se falhar (google-services.json ausente), o app segue 100%
  local e o botão "Entrar com Google" mostra aviso amigável.
- ⚠️ Ao CONFIGURAR o Firebase (google-services.json no `android/app/`), ainda
  é preciso aplicar o plugin `com.google.gms.google-services` no Gradle
  (settings.gradle.kts + app/build.gradle.kts), como no calistenia_app.
- **Micro-copy (V0.1.54):** as dicas da seção Nuvem explicam o fluxo —
  desconectado: "entre com o Google primeiro"; conectado: "toque em Enviar
  antes de atualizar/desinstalar; ao reinstalar entre com a MESMA conta e
  toque em Baixar".

#### Lembretes rápidos (notificação local) — sininho (V0.1.54/55)
- **`LembretesService`** (lembretes.dart, ChangeNotifier singleton) sobre
  `flutter_local_notifications` + `timezone`. Inicializado no `main()`
  (try/catch, como o Firebase). Canal `lembretes` (Importance.high).
- Fluxo: 🔔 na tela inicial (à ESQUERDA da lupa) → `_LembreteSheet` (folha
  `isScrollControlled` + **`useSafeArea` V0.1.55** para não subir por baixo da
  barra de status): campo de texto + DUAS linhas de `ActionChip`s de tempo
  (30 min · 2 h · 4 h · 24 h).
- ⚠️ **Duas linhas de tempo (V0.1.65):** a **1ª linha** agenda DIRETO ao tocar
  (`_agendar`), e tem o chip **"Outro"** (tempo exato via diálogo, `_outro`) ao
  lado do 24 h — readicionado na V0.1.66 (lembrete rápido preciso). A **2ª linha**
  (chips com "+" e cor de accent) **SOMA** em `_somado` (`Duration`); abaixo
  aparece um resumo "Daqui a X" + data/hora com **dia da semana por extenso**
  (V0.1.87/88: ex. "22/09 • 09:00 • Terça-feira", via `quandoComDiaSemana` em
  `lembretes.dart`; a pedido do usuário NÃO abreviar — pode quebrar para a 2ª
  linha) com **Limpar** e **Salvar**
  (`_salvarSomado`).
- ⚠️ **`_agendar` à prova de falha (V0.1.66):** retorna `Future<bool>` e usa
  `try/catch/finally` — o `finally` SEMPRE rearma `_agendando` (o botão nunca
  fica travado em cinza) e um erro de `zonedSchedule`/permissão vira um diálogo
  copiável (`_mostrarErroAgendar`). `_salvarSomado` só zera `_somado` se
  `_agendar` retornou true. Bug anterior (V0.1.65): se `agendar()` lançava, o
  `_agendando` ficava true → Salvar cinza para sempre e o lembrete não ia.
- ⚠️ **Ícone da notificação (V0.1.65):** `@drawable/ic_notif` (um "T" vetorial,
  silhueta branca) em vez de `@mipmap/ic_launcher` (que virava um quadrado na
  barra de status). Referenciado nos dois `AndroidInitializationSettings` (init
  foreground e background) e em `AndroidNotificationDetails(icon:)`.
- ⚠️⚠️ **`ic_notif` PRECISA de referência no manifesto (V0.1.67):** como ele é
  usado só por STRING em runtime (não via `R.drawable` no código), o build de
  RELEASE o REMOVIA (shrink de recurso "não usado") → `PlatformException(
  invalid_icon, resource ic_notif could not be found)` = notificações
  QUEBRADAS. Confirmado: no `resources.arsc` do APK v0.1.66, `ic_launcher`
  aparecia e `ic_notif` NÃO. Fix: um `<meta-data android:resource=
  "@drawable/ic_notif">` no `AndroidManifest.xml` cria uma referência ESTÁTICA
  (como o `android:icon="@mipmap/ic_launcher"`), mantendo o recurso no APK.
  **Regra:** qualquer drawable usado só por nome em runtime precisa ser
  referenciado no manifesto (ou num `res/raw/keep.xml`).
- **Busca da home acha lembretes (V0.1.65):** `_resultadosBusca` também casa
  `LembretesService.pendentes` por `texto` → seção "LEMBRETES"
  (`_cartaoLembreteResultado`, toca → abre a folha). Sem busca separada dentro
  dos lembretes.
- ⚠️ **Fluidez da folha (V0.1.56):** SEM `autofocus` e com `Padding` SIMPLES
  (não `AnimatedPadding`). A V0.1.55 tinha foco atrasado ~280ms + `AnimatedPadding`
  e o usuário sentiu "dois estágios + travadinha": o foco atrasado abria o
  teclado num 2º movimento e o `AnimatedPadding` animava POR CIMA da animação do
  próprio teclado (lag). Agora a folha sobe limpa (sem teclado) e o teclado só
  abre quando o usuário toca no campo, seguido 1:1 pelo `Padding`. `initState`
  chama `recarregar()` para a lista já vir fresca do disco.
- **`agendar`** pede a permissão (Android 13+, `requestNotificationsPermission`)
  e chama `zonedSchedule` com `AndroidScheduleMode.exactAllowWhileIdle` — alarme
  EXATO. O instante é `agora + duração` computado em UTC (lembrete relativo, o
  fuso não altera o instante absoluto). O `payload` carrega o texto.
- **Botões de reprogramar na notificação (snooze, V0.1.55):** o aviso traz
  `AndroidNotificationAction` **30 min · 2 h · 24 h** (`_snoozes`; Android mostra
  até ~3). Tocar num botão chama `LembretesService.reagendarPorAcao` — ESTÁTICO
  e autossuficiente (roda no isolate de BACKGROUND, com o app fechado):
  `DartPluginRegistrant.ensureInitialized()` + init tz/plugin, mapeia o
  `actionId` → `Duration`, lê o `payload` (texto) e reagenda; edita a lista
  persistida (`_mexerPendentesPrefs`: tira o id que disparou, põe o novo). O
  handler top-level `respostaNotificacaoBackground` (`@pragma('vm:entry-point')`)
  é registrado em `initialize` (+ `_respostaNotificacaoForeground` p/ o app vivo,
  que ainda dá `recarregar()` na lista visível). `showsUserInterface:false` +
  `cancelNotification:true` nos botões.
- ⚠️ **`SharedPreferences.reload()` (V0.1.56):** o snooze grava a lista de
  pendentes noutro isolate (app fechado). Sem `reload()`, o cache em memória do
  isolate do app ficava velho e o lembrete reprogramado NÃO aparecia nos
  "agendados". `_carregarPendentes` e a leitura do contador de id (`agendar` e
  `reagendarPorAcao`) fazem `reload()` antes de ler; a folha chama `recarregar()`
  no `initState`.
- ⚠️ **Reforço de entrega (V0.1.57):** contra "às vezes sem som / não aparece na
  tela bloqueada / conteúdo não aparece / ~1 min atrasado":
  - **Canal NOVO `lembretes_v2`** (`_canal`, `Importance.max` + `playSound` +
    `enableVibration`). O Android CONGELA som/importância na criação do canal —
    por isso trocamos o id; o antigo `lembretes` é apagado (`deleteNotificationChannel`).
  - `_detalhes(texto)`: `Importance.max`, `category.reminder`,
    `visibility.public` (mostra na tela bloqueada), `playSound`,
    `enableVibration` e **`BigTextStyleInformation(texto)`** (mostra o texto
    escrito inteiro; sem BigText o corpo era truncado).
  - **Arredonda o disparo para o minuto** (`_quandoAgendar`: zera os segundos) —
    tocava nos segundos seguintes e parecia ~1 min atrasado. Como a duração é
    sempre ≥ 1 min, o alvo nunca cai no passado.
  - Manifesto ganhou **`SCHEDULE_EXACT_ALARM`** (cobre Android 12, onde
    `USE_EXACT_ALARM` não existe) — sem alarme EXATO o Doze atrasa/segura o
    disparo com a tela bloqueada.
  - ⚠️ Reincidência de "não chega com o app fechado" costuma ser OEM (Xiaomi/
    Samsung/etc. matam o app) → orientar o usuário a liberar o app da economia
    de bateria. Não há fix 100% em código para isso.
- **Pendentes:** guardados em SharedPreferences (`lembretes_pendentes_v1`, id em
  `lembretes_prox_id_v1`) só p/ EXIBIR (texto + horário) e cancelar; os vencidos
  são podados no load. `cancelar(id)` → `plugin.cancel(id)`. A fonte de verdade
  do agendamento é o AlarmManager do Android (dispara com o app fechado).
- **Android:** `AndroidManifest.xml` ganhou `POST_NOTIFICATIONS`,
  `USE_EXACT_ALARM` (concedida automaticamente a apps de lembrete — sem prompt),
  `RECEIVE_BOOT_COMPLETED`, `VIBRATE` + os 3 receivers do plugin
  (`ActionBroadcastReceiver`, `ScheduledNotificationReceiver`,
  `ScheduledNotificationBootReceiver`). `app/build.gradle.kts` habilitou
  **core library desugaring** (`isCoreLibraryDesugaringEnabled = true` +
  `desugar_jdk_libs:2.1.4`), exigido pelo plugin.

#### Digitação por voz
- O formatador `LinhasNumeradas` só age quando o texto CRESCE e termina com `\n` — não interfere com backspace nem com voz.
- A correção de maiúscula (`maiusculaAposItem`) roda **2 segundos após pausa** na digitação (debounce), não durante — para não quebrar o ditado.

#### Links (até 3) e títulos de vídeo
- A caixinha guarda até 3 links (`Nota.links`, cada um com `url` + `titulo`).
- **Botões do diálogo (V0.1.48/49/50):** "Colar" (cola a área de transferência no
  1º campo vazio, ou no 1º) e "Limpar" (apaga todos os campos) — além de
  "Fechar" e "Salvar". Layout: linha 1 = Colar · Limpar · Fechar; linha 2
  (alinhada à direita, sob "Fechar") = Salvar (um `Column` no `actions` do
  AlertDialog — o Salvar em `Row` único estourava a largura do diálogo).
  Colar dispara a busca de título.
- No diálogo de link, ao colar URL do YouTube, após 600ms de pausa busca o
  título via oEmbed (`youtube.com/oembed`) e mostra o preview — o título é
  SALVO junto com o link (não vai mais para o comentário).
- Os títulos (ou a URL, se não for vídeo) aparecem SEMPRE abaixo da caixinha,
  uma linha por link, mesmo sem abrir o comentário — e permanecem ao fechar e
  reabrir o projeto.
- `_buscarTitulosPendentes` (no initState e após salvar links) busca o título
  de links de YouTube que ainda não têm título (ex.: dados migrados) e salva.
- Migração de dados antigos: campo `link` → `links[0]`; o `comentario` antigo
  que era o eco do título vira `links[0].titulo` e é limpo (comentário manual
  sem link é mantido).

#### Busca com destaque (V0.1.42 — reescrita)
- O termo ativo da busca é passado às caixinhas (`termoBusca`) e o destaque
  (fundo amarelo) é montado DENTRO do próprio `buildTextSpan` do TextField, por
  um `BuscaController extends TextEditingController` (editor.dart): o campo usa
  `_ctrl` do tipo `BuscaController` e `build` faz `_ctrl.termo = termoBusca`.
- ⚠️ **Por que mudou:** o antigo `_GrifoBuscaPainter` (CustomPaint por cima do
  texto) recalculava a geometria do TextField à mão e às vezes marcava a
  palavra/linha ERRADA (bug relatado). Como agora o destaque faz parte do MESMO
  layout do texto, nunca sai do lugar. Quando `termo` está vazio, o controlador
  delega ao `super.buildTextSpan` (preserva o sublinhado de composição do IME).

#### Busca GLOBAL na tela inicial (lupa) — V0.1.42
- A lupa da tela inicial (`ProjetosScreen`) agora busca **tudo**: nomes de
  projetos E o conteúdo (texto + comentário) das caixinhas em Tarefas e Ideias
  de todos os projetos. Com termo, `_resultadosBusca` monta um `ListView` com
  duas seções: "PROJETOS" (por nome) e "NAS CAIXINHAS" (`_ResultadoBusca`:
  projeto + aba + trecho destacado).
- Tocar num resultado de caixinha chama `_abrirNota`, que abre a
  `ProjetoScreen` já na aba certa (`abaInicial`), com a busca ativa e o termo
  destacado (`termoInicial`) e rolando até a caixinha (`notaAlvo` →
  `_irParaNota` via `Scrollable.ensureVisible` na GlobalKey da caixinha).

#### Menu de seleção (recortar/copiar/colar) ACIMA
- O menu de seleção usa o posicionamento PADRÃO do Flutter
  (`contextMenuBuilder: _menuSelecao` → `AdaptiveTextSelectionToolbar.editableText`),
  que abre ACIMA da seleção quando cabe.
- **Por que mudou (V0.1.38):** antes era forçado ABAIXO (`_menuSelecaoAbaixo`,
  `anchorAbove` impossível) para não cobrir a barra da caixinha. Mas abaixo da
  seleção o menu ficava em cima das ALÇAS de arrastar (que ficam abaixo do
  texto) — não dava para estender a seleção para várias palavras. Acima da
  seleção as alças ficam livres. Compensação: para seleções na 1ª linha o menu
  pode ficar perto da barra da caixinha (aceitável perto de não conseguir
  selecionar).
- Os labels (Copiar/Colar/…) e a posição já vêm resolvidos pelo
  `AdaptiveTextSelectionToolbar.editableText` — não precisa mais montar os
  botões na mão.

#### Comentário e títulos dos links
- Em **Tarefas:** o campo de comentário manual é toggle (expande/recolhe).
- Em **Ideias:** sempre visível se existir.
- Os TÍTULOS dos links ficam na mesma sub-caixinha, ACIMA do campo de
  comentário, e são sempre visíveis quando há links (nos dois modos).
- Texto em cor mais fraca (alpha 0.55).

#### Backup
- Botão ao lado da engrenagem na tela principal ("Copiar backup"): copia
  **todos os projetos** para o clipboard. **V0.1.59:** além da parte legível
  (`- - -`), anexa no fim um bloco `###TASKIX-BACKUP-JSON###` + o JSON COMPLETO
  (`exportarJson`). Assim "Restaurar de um texto colado" reconstrói TUDO
  fielmente (caixinhas separadas, comentários, links, checkbox). Backups antigos
  (só a parte legível) ainda restauram, mas com uma caixinha por aba.

#### Salvamento automático
- `Storage.instance.salvar()` é chamado após cada ação (criar, editar, excluir, reordenar, check, link, comentário).
- Dentro do `_CaixaNota`, o texto **salva a CADA TECLA** (`_mudou` grava na hora) —
  o debounce de 2s ficou SÓ para a correção de maiúsculas (`maiusculaAposItem`),
  nunca para o salvamento (ditado por voz não pode ser interrompido).
- **Arquivo v2:** `{"atualizadoEm": ms, "projetos": [...]}` — dados e horário
  gravados JUNTOS e de forma SÍNCRONA (após o 1º carregamento): ao retornar de
  `salvar()`, já está no disco. O horário nunca fica "mais novo" que o conteúdo
  (senão a nuvem velha sobrescreveria o texto novo no próximo login).
- Ao PERDER o foco e ao fechar a tela/o widget, o texto dos controladores é
  DERRAMADO no modelo (`_guardarTudo`) antes de `Storage.instance.salvar()` —
  cobre o texto que a IME ainda estava compondo (última palavra do GBoard) na
  hora de sair rápido da tela. O campo de comentário usa controlador próprio
  (`_ctrlComentario`, criado no initState) e só é derramado quando visível,
  para não sobrescrever comentário salvo por outro caminho.
- Ao fechar a tela ou o widget, força `Storage.instance.salvar()`.
- `_SalvadorDeVida` (main.dart) salva quando o app sai de primeiro plano (pausa/inativo/oculto) — reforço contra perder digitação recente ao fechar o app.
- ⚠️ **NUNCA copiar a lista do Storage para o estado das telas** (`List.of`):
  as telas devem apontar para a MESMA lista interna (`Storage._projetos`) —
  copiar desliga as edições do salvamento e os dados "somem". `_aoMudarStorage`
  e `_abrirConfig` re-atribuem a referência, sem cópia.

#### Chat com IA (V0.1.95) — módulo ISOLADO `lib/chat/`
Janela de chat com uma IA (gateway **OpenCode Go**, modelo `muse-spark-1.3-contributor`
com fallback) para discutir projetos; preset **Coach** = treinador do Calis Timer (vê o
desempenho do usuário). Aberto pela caixinha **ASSISTENTE** dos acessos rápidos da home
(ver `_AcessosRapidos`) — só aparece com o recurso ligado (flag `CHAT`). Até V0.1.109 era
um `FloatingActionButton.small` à esquerda do "+"; migrado para a caixinha em V0.1.110.

- **Separação (para um dia publicar na Play SEM o chat):** todo o chat vive em `lib/chat/`
  (`chat_config`, `chat_models`, `chat_service`, `chat_store`, `chat_screen`). O resto do app
  só o referencia em `projetos_screen.dart` (o botão), **atrás da flag** `ChatConfig.habilitado`.
  A flag é de COMPILAÇÃO: `--dart-define=CHAT=true` + `--dart-define=TASKIX_CHAT_URL=...`.
  Build sem esses defines = **sem chat** (botão nem existe; teste cobre isso em `chat_test.dart`).
- **Segurança (a chave do OpenCode NUNCA vai no APK/repo):** o app fala com um **proxy na VPS**
  (`/opt/taskix-chat/`, FastAPI, systemd, Caddy em `/taskix/*`) que guarda a chave. Auth = o
  **ID token do Firebase** do usuário logado (reusa `SyncService.entrarComGoogle`); o proxy
  valida o token (projeto `adm-projetos-f78e9`) e só aceita a conta do DONO (`OWNER_EMAILS`).
  Repo pode ser público — o APK não tem segredo utilizável. `TASKIX_CHAT_URL` vai por secret do CI.
- **Modo no título + capitalização (V0.1.96):** a AppBar mostra o modo ativo ("Chat · Conversa"
  / "Chat · Coach Calis"); o campo de texto usa `TextCapitalization.sentences`; o proxy capitaliza
  o início das frases da resposta da IA (`_cap_frases`).
- **Coach / Calis Timer:** no preset Coach, o proxy lê o desempenho do usuário no Firestore do
  projeto `calis-timer` (`users/{uid}`, SOMENTE leitura/GET) via service account e injeta um
  resumo RICO no prompt: planos (séries×reps×carga), evolução da progressão por exercício,
  check-ins por dia, conclusões e troféus, com um cabeçalho "como ler" (`calis_resumo.py`).
  Depende de 1 passo manual (colocar `calis-timer-sa.json` na VPS); sem ele, o coach pede ao
  usuário que descreva o treino (degradação graciosa). Detalhes no proxy: `calis_resumo.py`.
- **Âncora de data (V0.1.186):** o app envia `hoje: {data, dia, amanha_data, amanha_dia}`
  (`ancoraHoje()` em `chat_models.dart`) em `/chat` e `/chat_stream`. Motivo: a Muse
  entrou em loop ("amanhã é domingo", trocando Peitoral Foco 1 por Bike) porque a data
  vivia só no system-prompt e se perdia no histórico. Falta o patch do proxy
  (`/opt/taskix-chat`): usar `hoje` p/ injetar "📌 Hoje é {dia}, {data}. Amanhã é
  {amanha_dia}, {amanha_data}." colado na ÚLTIMA msg do usuário + regras duras: (a) nunca
  discutir dia/data com o usuário — correção de data é aceita na hora; (b) "hoje/amanhã"
  SEMPRE do cabeçalho, nunca do histórico; (c) treino do dia SÓ pela tabela
  dia-da-semana→treino do resumo, nunca adivinhar. Proxy antigo ignora `hoje` sem quebrar.
- **Conversa / projetos (V0.1.97):** no preset Conversa, o proxy injeta
  `/opt/taskix-chat/conhecimento/projetos.md` — um resumo CURADO e compartilhável dos projetos do usuário —
  para a IA responder perguntas básicas sobre eles. ⚠️ **FLUXO:** ao shipar uma funcionalidade
  importante em QUALQUER projeto, atualizar esse arquivo (curado, **sem** segredos/chaves/infra/
  estratégias de trading — vai para o gateway externo). Ver memória `feedback_muse_chat_projetos_md`.
- **Capitalização (V0.1.97):** o que o usuário envia é forçado a começar cada frase com maiúscula
  (`capitalizarFrases` em `chat_models.dart`); a resposta da IA também (no proxy, `_cap_frases`).
- **Muse + histórico (V0.1.98):** o assistente se chama **Muse** (título "Muse · <modo>", botão
  "Muse"). Histórico de conversas LOCAL (`Conversa` em `chat_models.dart`; `ChatStore` guarda
  várias conversas na chave `taskix_muse_convs_v1`, migra a antiga `taskix_chat_v1`). Na AppBar:
  ícone de histórico (abrir/apagar conversas), nova conversa, e o seletor de modo. Abre no modo
  **Coach** por padrão. No proxy, o Coach é **proativo** (elogia ganhos, aponta estagnação com
  "há N dias", sugere próximo foco, comenta empurrar×puxar) e o resumo traz "último recorde há Nd".
- **3 modos + UX (V0.1.99):** presets **Coach Calis** · **Projetos** (injeta `projetos.md`) ·
  **Geral** (neutro, sem contexto — pessoal/psicólogo; prompt com CVV 188 p/ crise). `ChatPreset`
  renomeou `livre`→`projetos` (migração em `deId`). **Segurar a bolha copia a mensagem inteira**
  (`Clipboard` + snackbar; `Text`, não `SelectableText`). O "pensando…" tem **contador
  segundos.décimos** (`Timer` 100ms). Memória da conversa: o proxy envia as mensagens recentes
  que cabem em `HISTORY_CHARS` (~24k chars).
- **Busca na internet SOB DEMANDA (servidor, sem APK novo):** novo `busca_web.py` no proxy
  (Tavily; chave `TAVILY_API_KEY` no `.env` do serviço — plano grátis 1.000 buscas/mês). Só
  pesquisa quando o usuário PEDE na mensagem ("pesquise na internet…", "veja no site…",
  "pesquisa pra mim…"); injeta um bloco datado "RESULTADOS DE BUSCA NA INTERNET" naquela
  resposta (teto 5 resultados/~4.5k chars, cache de 12h por termo). Sem chave/falha = fica
  desligada ou a IA avisa e segue com o que sabe. Fora do pedido, o Muse continua sem internet
  (o `contexto_ia.md`/`INSTRUCOES.md` documentam). Custo: ~1 chamada HTTPS + bloco pequeno só
  na resposta pesquisada.
- **Novidade científica do dia (servidor, sem APK novo):** novo `novidade.py` — 1x/dia, só
  entre 09–19h (Brasília), na 1ª mensagem da janela ainda sem novidade. Tópicos giram por
  data (neurociência, hipertrofia, atividade física, sono… — editável em `TOPICOS`); títulos
  já usados não repetem (estado em `/var/lib/taskix-chat/novidade.json`, escrita liberada via
  `ReadWritePaths` no systemd). Bloco curto (~1,5k chars) manda encaixar só se couber no
  assunto, senão citar de passagem. Custo: 1 busca Tavily/dia + bloco em 1 resposta/dia;
  sem chave/falha/fora da janela = desligada sozinha. Testes em `tests_novidade.py`.
- **Tempo em Lajeado/RS (servidor, sem APK novo):** novo `tempo.py` no proxy
  (Open-Meteo, sem chave): atual+máx do dia+chuva por turno (manhã/tarde/noite).
  Entra sob pergunta explícita (qualquer hora, com guarda anti-"tempo"=duração)
  ou automático na 2ª msg da manhã (05–12h, 1x/dia). Cache 90 min + estado em
  `/var/lib/taskix-chat/tempo.json`. Testes em `tests_tempo.py`.
- **Placar do tempo (servidor, sem APK novo):** `tempo.py` salva o palpite do
  dia dos 3 modelos (ECMWF/GFS/ICON) e apura o anterior (temp: menor erro na
  máxima; chuva: mais turnos certos, >0,2 mm) contra o best_match. Placar
  semanal vai às segundas e sob "qual modelo acertou mais?"; a Muse sempre
  cita a fonte (Open-Meteo).
- **Armazenamento:** a conversa atual é local (`chat_store.dart`, chave `taskix_chat_v1`) —
  **não** toca no `Storage` dos projetos nem na cadeia de proteção (REGRA DE OURO intacta).
- **Regras do chat que valem hoje** (detalhe na versão citada, no `CHANGELOG.md`; outras correções do chat estão só lá):
  - A voz on-device (sherpa) sintetiza num isolate, fora da thread da UI: na thread da UI, o app trava (ANR) ao ouvir (V0.1.146; `MUSE.md` §3).
  - Erros do chat vão para o `Diagnostico` (buffer local); o menu ⋮ → "Relatório de erros" envia, compartilha ou limpa (V0.1.146).
  - Ditado: o reconhecedor nativo morre numa pausa curta sem emitir `done`, e o reinício vem pelo erro (`_reabrirVoz`, guardando o parcial). Parcial vazio é ignorado e o resultado nunca encolhe o texto da caixa (V0.1.155 e V0.1.160; `MUSE.md` §6).

### 8.7 Histórico de decisões

As decisões já tomadas, com o motivo de cada uma, estão em [`docs/decisoes.md`](docs/decisoes.md). Antes de mudar algo já decidido (nuvem manual, layout, voz, backup), leia a linha da decisão.

### 8.8 Sugestões futuras (backlog de ideias)


> Ideias levantadas e ainda NÃO implementadas (nenhuma aprovada até agora).
> Ordem = da mais sinérgica com o que já existe para a menos.

- ⭐ **Data de vencimento por tarefa + lembrete automático** — marcar "vence tal
  dia/hora" numa caixinha e ela agenda a notificação sozinha (reusa
  `LembretesService`); tarefas atrasadas ganham destaque. Fecha o ciclo notas ↔
  lembretes.
- **Widget na tela inicial do Android** com as tarefas de um projeto —
  **INTERESSA ao usuário, mas NÃO agora** (marcado 2026-08-21 p/ retomar depois).
- **Arquivar projeto** (em vez de só excluir) — concluídos saem da lista
  principal sem perder conteúdo; aba/filtro "Arquivados".
- **Fixar (pin) projeto no topo** — além de "em andamento".
- **Lembrete recorrente** (diário/semanal) — reusa o motor de notificação
  (`matchDateTimeComponents`).
- **Etiquetas/cores por projeto** + filtro rápido. (Parcial desde V0.1.92: a
  cor da pasta já agrupa nas seções FOCO/PRÓXIMOS; falta filtro/multietiqueta.)
- **"Limpar concluídas"** — apagar/arquivar de uma vez as caixinhas marcadas.
- **Compartilhar 1 projeto como texto** (hoje há PDF e "copiar tudo").
