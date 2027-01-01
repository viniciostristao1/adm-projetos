# Changelog do Taskix

Uma entrada por versão, **a mais nova no topo**, no formato `- **V0.1.N — <resumo>:** …`. Ao publicar, a versão vai para três lugares com o mesmo N: `pubspec.yaml`, `lib/versao.dart` (gerado) e uma entrada nova no topo da lista abaixo (AGENTS §4; skill `publicar-taskix`). O `test/versao_test.dart` confere que a entrada mais nova bate com o `pubspec.yaml`.

Este arquivo é história. O que vale hoje está no `AGENTS.md` (regras e comportamento) e no `MUSE.md` (a Muse). Até 2026-12-10 o changelog ficava no AGENTS §8.6, com as entradas da V0.1.100 à V0.1.169 em ordem crescente; ao mudar para cá, tudo ficou em ordem decrescente.

## Numeração antiga do AGENTS (até 2026-12-02)

| Antes (até 2026-12-02) | Agora |
|---|---|
| REGRA DE OURO (sem número) e §11 Restrições e cuidados | §1 |
| §9 Padrões de código | §2 |
| §8 Comandos úteis e §10 Testes | §3 |
| §7 CI/CD e §12 Fluxo de release | §4 |
| §1 Visão geral · §2 Estrutura · §3 Modelos · §4 Temas · §5 Fluxo de telas | §8.1 a §8.5 |
| §6 Comportamentos específicos (e o changelog `- **V0.1.N`) | §8.6 |
| §13 Histórico de decisões · §14 Sugestões futuras | §8.7 · §8.8 |

As entradas do changelog escritas antes de 2026-12-02 citam a **numeração antiga** (ex.: "§12", "§6"); use esta tabela. `MUSE.md §N` é a numeração do `MUSE.md`, que não mudou.

## Versões

- **V0.1.239 — sai a Muse, entra a ponte com o chat do Claude:** pedido do dono. (1) **Saiu** a aba Muse, a voz, o ditado do chat e a previsão do tempo (o servidor foi desligado em 26/12/2026): `lib/chat/`, `muse_blob`, `voz_config`, `push_tempo`, `refresh_madrugada`, `nav_bus`, `assets/muse`, 9 pacotes e a permissão de microfone do app. O ditado do teclado não muda. As conversas antigas **ficam** no aparelho e podem ser salvas em texto (Configurações → Backup); o modelo de voz baixado é apagado para liberar espaço. (2) **Entrou** a ponte (`lib/ponte.dart`, `ponte/`): o dono pede no chat uma anotação ou lembrete e puxa a tela de Projetos para baixo; só acrescenta, e o texto das notas não sai do aparelho. (3) **Corrigido:** lembrete diário ou semanal sumia da lista ao reabrir o app, mas continuava tocando e não dava para cancelar. (4) "Relatório de falhas" passou para Configurações → Backup.
- **V0.1.238 — REVERTIDO o novo layout do V0.1.237 (volta ao V0.1.236):** o dono não gostou do redesenho (pílulas no topo, dock à direita dos cards, barra única acima do teclado, tema Nordic Azul) e pediu exatamente a versão anterior de volta. `git revert` do commit do V0.1.237 → código idêntico ao V0.1.236 (barra de ferramentas no TOPO de cada card, AppBar normal, 6 temas, sem Nordic). Só o NÚMERO sobe (0.1.236 → **0.1.238**) para instalar POR CIMA do 0.1.237 sem downgrade (Android bloqueia versionCode menor) e sem desinstalar (a regra do backup). Suíte verde. Lição registrada: redesenho grande de UI = mostrar mockup/preview e ter OK antes de shipar release.
- **V0.1.236 — causa raiz do "opaco no foco" + lista atrás da caixa de verdade:** auditoria (nenhum `if (hasFocus)`/flag de foco/teclado muda o visual; `BackdropFilter` sempre ligado; `filled:false`+`fillColor` transparente blindam o tema; `Stack` único; `GlobalKey` impede remontagem) + probe em teste: o `SizeChangedLayoutNotifier` NÃO dispara no 1º layout → a altura nascia 0 e a entrada (transparente, com texto atrás) era o estado NÃO medido; na 1ª mudança de tamanho o `SizedBox`+padding empurravam a lista p/ cima da caixa (visual "opaco", travado). Fix: removido o espaçador (lista full-height atrás da caixa de verdade; só o padding compensa) + medição já no 1º frame (`_medirCaixa` no post-frame + notifier). `flutter analyze` limpo; suite verde.
- **V0.1.235 — caixa com estilo fixo + vidro sempre ligado:** auditoria não achou nenhum ramo de cor por foco/teclado (cor, `filled:false`+`fillColor` transparente e bordas `none` incondicionais; `Stack` único com `adjustResize`; `GlobalKey` impede remontagem) — o estilo foi guindado p/ fonte única `EstiloCaixaComposer` (`lib/chat/composer_style.dart`, sem parâmetro de estado; travado por `test/composer_style_test.dart`); fundo a 90% e `BackdropFilter` sigma 4 sempre ligado (nunca desliga). `flutter analyze` limpo; suite verde.
- **V0.1.234 — caixa translúcida a 85% e igual com foco:** o fundo passa de ~70% p/ 85% (texto de trás discreto) e o campo ganha `fillColor` transparente explícito (blindagem contra o `inputDecorationTheme` global com `filled:true`) — verificado que não há nenhum ramo de cor por foco/teclado, o Stack é preservado com `adjustResize` e a `GlobalKey` impede remontagem; o visual é idêntico em repouso, tocando, digitando e com teclado. `flutter analyze` limpo; suite verde.
- **V0.1.233 — caixa flutuante translúcida:** a lista ocupa a tela inteira e a caixa fica POR CIMA (Stack), na mesma altura; fundo ~70% sem desfoque (opção do usuário: só transparência, mais leve) e borda mais suave. Espaço inferior da lista = altura real medida (`_caixaKey` + `SizeChangedLayoutNotifier`, acompanha o crescimento ao digitar); chips/fade/↓ sobem junto; teclado segue subindo com a caixa (resize do Scaffold). `flutter analyze` limpo; suite verde.
- **V0.1.232 — composer em 2 linhas estilo Claude:** sem texto, a caixa é UMA linha (+ | campo | mic | blob); ao digitar, o campo sobe p/ a linha de cima em largura total e os botões (+, X, mic, enviar) descem p/ baixo. Cresce p/ cima até 6 linhas e rola por dentro; com texto, o blob vira seta de enviar (mesmos gestos: toque envia, segurar grava). Apagar/enviar volta à linha única. Campo preservado por GlobalKey (troca de linha sem perder foco/teclado). `flutter analyze` limpo; suite verde.
- **V0.1.231 — botão pasta no topo do chat:** entre a seta de voltar e o chip de modo, ghost `folder_outlined` 24px na `corTopo` (laranja no escuro; escondido na busca). Toque sai do chat e abre a aba Projetos (`popUntil(isFirst)` + `abrirAbaProjetos` em `nav_bus.dart`, registrado no `HomeShell`) — mesmo destino do botão da barra inferior, sem diálogo extra (saída igual ao voltar: `dispose` salva via fila, stream segue no service). `leadingWidth:96` (= 2×40) espelha as actions (2×48) p/ o chip continuar centrado na tela. `flutter analyze` limpo; suite verde.
- **V0.1.230 — barra inferior um pouco maior e mais transparente:** altura 52→58 (pílula/toque seguem ≥48dp por aba) e fundo 65%→55% (blur 18 mantido; conteúdo por baixo aparece mais). `test/barra_test.dart` atualizado (altura ≤58). `flutter analyze` limpo; suite verde.
- **V0.1.229 — barra um pouco maior e mais transparente:** altura 48→52 (pílula 36, vão 8px; toque 48dp+ por aba) e fundo 72%→65% (blur 18 mantido). Teste atualizado (altura ≤52). `flutter analyze` limpo; suite verde.
- **V0.1.228 — barra inferior mais justa + mais transparência:** (1) altura 56→48 (pílula 36, vão 6px em cima/embaixo; toque segue 48dp por aba; indicador laranja de 36px respeita a altura nova). (2) fundo 88%→72% + blur 12→18 (conteúdo por baixo perceptível; cor base segue vindo do tema, vale p/ todos sem ajuste por tema). `test/barra_test.dart` atualizado (altura ≤48). `flutter analyze` limpo; suite verde.
- **V0.1.227 — barra inferior mais baixa + Muse do tamanho dos ícones + fundo translúcido:** (1) altura 64→56 + respiros externos 4/10→2/8 (visivelmente mais baixa); fileira estica na altura e o `InkWell` preenche a célula (56px ≥ 48dp de toque por aba). (2) Muse 56→30px (mesmo tamanho visual dos ícones de 26px), centralizada, SEM o anel de contorno; toque com padding invisível (48x48). (3) fundo a 88% + `BackdropFilter` blur 12 (conteúdo aparece de leve ao rolar por baixo; legível em todos os temas, testado com e sem CHAT). `test/barra_test.dart` (sem overflow, altura ≤56, alvos ≥48). `flutter analyze` limpo; suite verde.
- **V0.1.226 — previsão em BULLETS + anti-duplicata do push:** (1) `PushTempo.montarMensagem(corpo)` (dropou o título) → a conversa mostra "Aqui está a previsão de hoje em Lajeado:" + `• mín/máx · céu` + `• chuva` + "Próximos 3 dias:" com nomes COMPLETOS (Domingo/Segunda…) em bullets + `🧠 Curiosidade do dia`. Título da notificação não é mais repetido na conversa. (2) [SERVIDOR] `tempo._msg_dia` reformatado em bullets (`_DIAS_LONGOS`); `push.py` ganhou `tag`+`collapse_key` fixos → o FCM SUBSTITUI a notificação anterior (nunca acumula; fim da duplicata do push; o alarme local reserva já estava off na V0.1.224). flutter analyze limpo.
- **V0.1.225 — bolhas do chat da Muse mais largas e equilibradas:** mensagens ocupam ~90% da largura (era 0.9 mas o texto não preenchia), espelhadas (Muse esquerda sem caixa, usuário direita em bolha). Padding lateral SIMÉTRICO 14dp (`_bolha` + `_bolhaStream`); removido o `Padding(right:8)` EXTRA no texto da Muse que apertava e deixava gaps no fim das linhas (fonte serifada do tema Dark). Prévia (PNG headless) aprovada pelo dono. flutter analyze limpo. (Servidor, à parte: `opencode_reaper.sh` cron 30min reinicia OpenCode >850MB só quando ocioso — fim da limpeza manual.)
- **V0.1.224 — fim da notificação DUPLICADA + conversa pega a curiosidade mesmo abrindo cedo + condição do céu:** (1) o dono recebia DUAS notificações iguais às 6:15 (PUSH FCM + ALARME LOCAL reserva que voltou a disparar). Desliguei a reserva local (`reservaTempoLocalAtiva=false` em `refresh_madrugada.dart`): `agendarPrevisaoTempo` CANCELA os slots + o alarme de madrugada em vez de agendar; `armarRefreshMadrugada`/callback se auto-cancelam. Push FCM = fonte única. (2) `ChatStore.anexarPrevisao` atualiza a previsão do dia se ficar MAIS RICA (cresceu ≥20 chars = ganhou a curiosidade depois das 6:15) — a guarda só-por-data bloqueava quem abria antes das 6:15 (`_chaveConvTempoMsg`). (3) [SERVIDOR, sem APK] `tempo.py` + `weathercode`: CONDIÇÃO DO CÉU (ensolarado/parc. nublado/nublado/nevoeiro/…) no título de hoje e nos próximos dias, com emoji coerente (☀️/⛅/☁️). flutter analyze limpo.
- **V0.1.223 — conversa da previsão SEMPRE atual (não depende do toque):** o toque na notificação do push, em cold-start (app fechado a noite toda), nem sempre abria/atualizava a conversa — o roteamento de toque do FCM (`getInitialMessage`/`onMessageOpenedApp`) é instável no Android → a conversa ficava com a previsão de ONTEM. Fix: `sincronizarPrevisaoTempo` (roda no initState, a cada abertura) agora ANEXA a previsão de HOJE na conversa "Previsão do tempo" (1x/dia, guarda de data `_chaveConvTempoData` em `ChatStore.anexarPrevisao` — sync e toque não duplicam). `PushTempo.montarMensagem(titulo,corpo)` virou público p/ o sync usar o MESMO texto do push. O toque segue tentando abrir a conversa (best-effort); mesmo que só abra o app, a previsão de hoje já está lá. flutter analyze sem erros (fora o `nome!` órfão pré-existente).
- **V0.1.222 — botões do topo do projeto viram ícones Material + FAB com respiro:** os botões Pastas/PDF/Copiar/Excluir/Voltar eram glifos DESENHADOS À MÃO (`_TopoPainter`) e pareciam fora do padrão; trocados por ícones Material (`folder_outlined`/`picture_as_pdf_outlined`/`copy_all_outlined`/`delete_outline`/`arrow_back_rounded`; o de pastas alterna com `view_agenda_outlined`). `_BotaoTopo` agora recebe `IconData` (removidos `enum _GlifoTopo` + `_TopoPainter`). FAB (`_botaoFlutuante`): `Padding(bottom: embutido?94:12, right: 8)` — subiu da barra inferior e saiu de encostado na direita (o dono reclamou). De passagem, corrigido um `@override` deslocado (estava no `_botaoFlutuante`; movido p/ o `build`). Prévia aprovada pelo dono antes do build. flutter analyze sem erros (infos de estilo pré-existentes).
- **V0.1.221 — previsão sempre na MESMA conversa (não cria uma por dia):** `ChatStore.anexarPrevisao` usa uma conversa DEDICADA "Previsão do tempo" (id guardado em `taskix_muse_conv_tempo_v1`); cada toque ANEXA a fala do dia e abre nela (recria só se o usuário apagou). `_abrirMusePrevisao` passou a chamar esse helper (import `chat_models` removido do projetos_screen). No servidor (proxy, sem APK): a linha de "notícia científica" foi REMOVIDA do corpo da notificação das 6:15 (`tempo.mensagens_notif`) — eram só títulos sem informação, viravam ruído. flutter analyze sem erros.
- **V0.1.220 — tocar no push: a Muse abre JÁ com a previsão completa (sem pergunta falsa):** a V0.1.219 fazia a Muse RE-RESPONDER uma pergunta fabricada, e a resposta saía MAIS POBRE que a própria notificação (o caminho de chat do tempo injeta menos que `mensagens_notif`). Corrigido: novo bridge `previsao:` no `LembretesService` (texto da msg da Muse em base64 no payload / cru no disco; `avisarPrevisao`/`salvarPrevisao`/`lerEConsumirPrevisao` + handlers fore/background). `push_tempo.dart` monta a mensagem de abertura a partir do próprio push (título+corpo = previsão COMPLETA) e usa esse bridge nos 3 estados. `ProjetosScreen._abrirMusePrevisao` cria uma `Conversa.nova(geral)` com 1ª mensagem `ChatMessage.ia(...)` (título "Previsão do tempo"), salva e abre por `conversaId` — SEM chamar a IA. Usuário segue o papo normalmente. flutter analyze sem ERROS (infos/warnings de estilo pré-existentes).
- **V0.1.219 — tocar na previsão abre a Muse num papo sobre o tempo:** antes o toque fazia o padrão do Android (abria a aba Projetos). Agora reusa o bridge de "alarme inteligente" (`payloadMuse('geral', pergunta)` + `salvarPedidoMuse`/`avisarPedidoMuse`): tocar abre a Muse perguntando "Como está a previsão do tempo hoje em Lajeado?" (o proxy injeta o tempo sob pergunta). 3 estados tratados em `push_tempo.dart`: 1º plano (notificação local com payload Muse), 2º plano vivo (`onMessageOpenedApp`→avisarPedidoMuse), app morto (`getInitialMessage` via `consumirToqueInicial` no `main()` ANTES do runApp → salvarPedidoMuse no disco, ProjetosScreen consome no initState). A previsão completa segue legível na própria notificação (BigText, é só expandir). flutter analyze sem erros (fora o `_temaBase` órfão).
- **V0.1.218 — previsão das 6:15 por PUSH do servidor (FCM):** o alarme LOCAL das 6:15 não dispara em alguns Androids (bug do caminho local da previsão; os lembretes comuns, mesmo motor, funcionam). Novo `lib/push_tempo.dart`: `firebase_messaging` cria o canal `tempo_push_v1`, pega o token e registra em `/registrar_push` (proxy); em 1º plano mostra notificação local; chamado no `main()` (fire-and-forget). Manifesto: meta-data `default_notification_channel_id`/`default_notification_icon` (ic_tempo). Servidor (`/opt/taskix-chat`): `push.py` (FCM HTTP v1, SA PRÓPRIA do projeto adm-projetos-f78e9) + `POST /registrar_push` + cron `enviar_tempo_push.py` (6:15 BRT = 09:15 UTC, seg–sáb). Alarme local vira RESERVA. ⚠️ depende de o dono subir a SA `adm-projetos-sa.json` na VPS. flutter analyze sem erros (fora o `_temaBase` órfão pré-existente da V0.1.209).
- **V0.1.217 — contorno fino na Muse da barra:** uma linha (outline do tema, 1.5px) ao redor do rosto recortado. flutter analyze sem erros.
- **V0.1.216 — barra só-ícones (proposta 04 eleita no laboratório):** Projetos/Estudos sem rótulo (só outline 26px, Tooltip p/ acessibilidade); Muse centralizada maior mantida. flutter analyze sem erros.
- **V0.1.215 — pronúncias mindfulness + horário H:MM:** mindfulness→maindifulnes (dict, sem plural) e regra H:MM→H e MM (5:15→cinco e quinze) nos DOIS lados (proxy + _normalizarFala; só minúsculas, MM/RM intactos); MUSE.md §4. flutter analyze sem erros.
- **V0.1.214 — avatar inline sem anel + check preto no Creme:** (1) Muse no meio da fileira (sem elevar/sobressair), rosto recortado do PNG via ClipOval+OverflowBox (corta o anel laranja da borda, ocupa quase todo o círculo de 56px) em todos os temas. (2) Creme: bolinha de em andamento preta com V branco (mesmo tamanho/formato; demais temas intactos). flutter analyze sem erros.
- **V0.1.213 — topo Creme sem laranja + avatar com anel único:** no Creme, chip de status com fundo preto/texto branco e ghost buttons (voltar, menu, letra do modo) em preto sólido via corTopo (opt-in nos helpers); laranja fica só no item ativo da barra. Avatar da barra: fora o círculo extra (fundo + borda + anel do PNG empilhavam 3 anéis) — só o PNG (anel único) em 56px, em todos os temas. flutter analyze sem erros.
- **V0.1.212 — leitura preservada no chat (só desce sozinho perto do fim):** _rolarFim ganha forcar (só o botão ↓) e passa pelo helper puro deveRolarParaFim (testado): foco/toque/digitar/teclado/envio/streaming preservam a posição lendo mensagens antigas; abrir a conversa (_abrirNoFim) segue incondicional. flutter analyze sem erros.
- **V0.1.211 — barra central elevada + ícones outline:** proposta 03 das prévias: a aba Muse virou botão circular elevado no centro (62px, anel na cor do fundo, rosto maior); Projetos/Estudos laterais com ícones outline (antes preenchidos). Sem Muse (build sem CHAT), fileira simples. Clip da barra movido p/ o ClipRRect interno (o elevado ultrapassa o topo). flutter analyze sem erros.
- **V0.1.210 — voltar em Estudos respeita a pilha interna + botão voltar:** o PopScope externo do shell disparava JUNTO com o interno e roubava o gesto p/ Projetos (o teste só cobria a tela isolada). Agora Estudos avisa a raiz via ValueNotifier (centralizado em _definirModoPastas) e o externo só troca de aba na raiz. Seta voltar ghost à esquerda do título (só embutido; glifo novo _GlifoTopo.voltar): dentro de pasta volta à grade, na grade vai p/ Projetos. Teste de nível shell que falha sem o fix. flutter analyze sem erros.
- **V0.1.209 — removidos os temas Terracota e Escuro:** pedido do usuário (só os chamados assim; a cor de pasta e o asset do anel não são tema e ficaram). Saíram Modo.escuro/claude, AppCores.escuro/claude, _temaEscuro/_temaClaude e os especiais de UI (bolinhas apagadas, linha 1px, raio 10); quem tinha salvo cai no Azul. JetBrainsMono (só servia ao terminal) saiu do bundle. Ficam 6 temas: Azul, Dark Game, Ônix, Dark, Creme e Papel. flutter analyze sem erros.
- **V0.1.208 — composer com texto largo + botões sobre a última linha:** o campo volta a ter a largura inteira da caixa (Stack): o texto vai de borda a borda e a fileira (+ à esquerda, X/mic/blob à direita) flutua SOBRE a última linha via Positioned; padding inferior 46 desvia só ela. minLines 1/maxLines 4, resto intacto. flutter analyze sem erros.
- **V0.1.207 — composer estilo Claude (1 linha + botões lado a lado, teto 4):** o campo passa de minLines 3/maxLines 10 p/ minLines 1/maxLines 4 e a linha de controles (+, X limpar, mic, blob) sai de baixo e vai p/ a MESMA linha do texto (Row end-aligned: + | campo flex | X? | mic | blob). Cresce 1 linha por vez até 4 e rola por dentro; apagar/enviar (_ctrl.clear) volta sozinho p/ 1 linha. Largura e botões intactos. flutter analyze sem erros.
- **V0.1.206 — botão + de volta por cima da barra:** com o extendBody da V0.1.202 o Scaffold interno ficou full-height e o FAB das telas embutidas caiu ATRÁS da barra flutuante externa (o + sumia atrás do Estudos; a sombra dele parecia defeito). Fix: FAB sobe 78px (64 da barra + 4 + 10 dos respiros) em ProjetosScreen (sempre embutida) e em ProjetoScreen só quando embutido (aba Estudos; em rota cheia segue normal) via _botaoFlutuante(). flutter analyze sem erros.
- **V0.1.205 — sombra contida na barra/FAB nos claros:** o FAB preto (elevation 2) flutua sobre a ponta direita da barra flutuante (região do Estudos, com extendBody) e a sombra caía ali como borrão no Creme/Papel — elevation/highlight zerados nesses temas (botão chapado). Barra ganhou clipBehavior antiAlias p/ nada pintar fora dos cantos arredondados. flutter analyze sem erros.
- **V0.1.204 — caixa do chat em cor única + sombra da barra contida nos claros:** (1) o TextField herdava o filled do tema e pintava um bloco mais escuro DENTRO do Container da caixa (todos os temas) — filled: false no composer, na nota e no comentário (o fundo passa a ser só o do container). (2) a barra flutuante inferior desenhava sombra preta (blur 18) nos temas não-planos — no Creme/Papel vazava para fora como defeito; Creme/Papel ganharam o tratamento plano (borda 1px, sem sombra). flutter analyze sem erros.
- **V0.1.203 — composer estilo Claude (tudo dentro da caixa) + respostas de 1 toque horizontais + fix título Creme/Papel:** (1) **`_barraEntrada` reescrito:** a coluna de botões que flutuava FORA da caixa saiu; agora é UMA caixa (`Container` com borda arredondada 26) contendo o `TextField` (sem borda própria, `InputBorder.none`; mantém minLines 3/maxLines 10 e comportamento) e, embaixo, uma linha de controles: **"+" circular à esquerda** (substitui o clipe, chama `_anexar`), e **mic azul + blob da Muse à direita** (blob = enviar no toque / gravar no segurar, agora 56→40px). O **X limpar** saiu do `suffixIcon` e virou botão nessa linha. A caixa ficou **mais larga** (ocupa o espaço dos ícones externos). (2) **Respostas de 1 toque HORIZONTAIS de novo** (`_sugestoes`): `Row` de chips `Flexible` lado a lado, **fonte 13.5 mantida** (não encolhe) — padding enxuto (10) e divisão de largura; se um texto não couber, elipsa (`maxLines:1`) sem mudar a letra. `padBaixoLista` voltou a reservar ~1 linha (58) em vez de por-chip. (3) **Fix:** o título "Taskix" nos temas Creme/Papel ficava ESCURO sobre a AppBar escura (o `titleTextStyle` do tema vencia o `foregroundColor`); agora o `Text('Taskix')` força `color: appBarTexto` (claro, como os ícones). `flutter analyze` limpo. Validado por render.
- **V0.1.202 — home sem retângulos: cards fundem no fundo + AppBar escura no tom do tema + lista rola atrás da barra flutuante:** (1) **Cards do projeto:** no ramo plano o fundo deixou de ser `app.projetoCard` (mais claro) e passou a FUNDIR com o fundo da tela — `baseDecor = null` em Creme/Papel/Azul/Escuro/Dark (Claude mantém a linha de 1px; neumórfico mantém o relevo; Ônix já era assim). Sobra só a barrinha colorida à esquerda + o espaçamento; texto/ícones seguem em `projetoTxt` (contrasta com o fundo). (2) **AppBar escura:** `projetos_screen` calcula `appBarFundo`/`appBarTexto` pelo brilho de `fundoInicio` — tema CLARO → fundo = `textoUI` (escuro) + ícones/título claros; tema ESCURO → `barraFerramentas` + texto claro. `elevation/scrolledUnderElevation:0` + `surfaceTintColor:transparent` p/ barra sólida. (3) **Lista atrás da barra flutuante:** `HomeShell` ganhou `extendBody:true` (conteúdo vai até o fim da tela, por trás da barra; o padding da barra entra no MediaQuery, então FABs/SafeArea das abas sobem sozinhos) + um **fade** na base (gradiente p/ `scaffoldBackgroundColor`). `conversas_screen` subiu o padding de fundo 16→110 p/ o último item não ficar atrás da barra. `flutter analyze` limpo. Validado por render (Creme).
- **V0.1.201 — chat sem corte duro: Muse sem caixa (todos os temas) + respostas prontas como overlay com fade + botão ↓ transitório:** (1) **Muse sem caixa:** `_bolha` e `_bolhaStream` tiravam a `decoration` só no Dark — agora `decoration: null` p/ a Muse em TODOS os temas (texto direto no fundo, contínuo; a SUA bolha mantém o preenchido). (2) **Respostas prontas viram overlay:** saíram do composer (`_barraEntrada`) e agora são `Positioned(bottom)` no Stack da lista, chips com fundo translúcido (`cs.surface.withValues(alpha:.82)`); a `ListView` ganhou `padding.bottom` dinâmico (~50px/chip) p/ o texto ROLAR ATRÁS delas, com um **fade** (gradiente p/ o `scaffoldBackgroundColor`) no fim — fim de corte reto, sensação de continuidade. (3) **Botão ↓ transitório:** era fixo quando `_longeDoFim`; agora só aparece ENQUANTO rola e some ~1,5s depois (`_mostrarBotaoRolar` + `Timer` no `_aoRolarConversa`, `AnimatedOpacity`+`IgnorePointer`), acima dos chips. Validado por render headless (Dark + Creme). `flutter analyze` limpo.
- **V0.1.200 — Muse: teclado minimiza ao enviar + cão de guarda no streaming (latência percebida):** (1) **Teclado:** `_enviar()` reabria o teclado no fim (`_foco.requestFocus()`) e ele tapava a resposta — agora faz `_foco.unfocus()` ao enviar (blob OU mic azul) e no fallback; edição de msg (2588) e cancelar-gravação (1187) seguem com foco. (2) **Streaming robusto:** o loop SSE (`chat_service._rodar`) não tinha timeout → conexão móvel travada no meio pendurava p/ sempre, sem erro, e o usuário só recuperava saindo/voltando ("saí e entrei e apareceu", 07/11). Adicionado **cão de guarda de inatividade de 20s** (`.timeout` no stream) + **conexão 190s→25s** + `client.close()` no `finally`; ao estourar, salva o parcial ou cai no `_fallbackEnvio` (envio não-stream robusto). **Servidor (já no ar, sem APK):** `tempo.py`/`busca_web.py` — fetches síncronos de enriquecimento com timeout curto no chat (Open-Meteo 20→5s, parametrizado; placar 20→6s; Tavily 25→8s) e previsão automática da manhã agora é CACHE-ONLY (não re-busca em loop quando o Open-Meteo está lento — era o retry-storm das 5:47). `flutter analyze` limpo nos arquivos.
- **V0.1.199 — tema Dark (espelha o app do Claude) + botão ↓ no chat:** novo `Modo.dark` (8 temas): preto quente `#1E1D1C`, superfícies `#262524`, terracota `#D97757`, títulos serifados; no chat a resposta da Muse vai direta no fundo em SourceSerif (sem bolha) e a sua bolha é cinza-escura; composer com contorno visível só no Dark. Botão flutuante ↓ (`FloatingActionButton.small`, heroTag `rolarFim`) aparece longe do fim (`longeDoFimLista` puro em `chat_models.dart`, testado) e chama `_rolarFim()`. Anel da Muse: terracota no Dark. Demais temas intactos. `flutter analyze` limpo nos arquivos.
- **V0.1.198 — pronúncias mm/layout (+ `app` já existia):** `mm`→"milímetros" (`1 mm`→"milímetro", minúsculo p/ não quebrar "MM"; espelha o `kg`) e `layout/layouts`→"leiáut/leiáuts" nos DOIS lados (`PRONUNCIA_FALA` no proxy + `_normalizarFala` no app; serviço reiniciado). `app`→"ép" o usuário pediu mas já existia desde a V0.1.136 — conferido, sem duplicar. `MUSE.md` §4 atualizado. `flutter analyze` limpo no arquivo.
- **V0.1.197 — removidos os temas Bege e Claro:** pedido do usuário (os claros agora são Creme e Papel). Saíram `Modo.bege`/`Modo.luz`, `AppCores.bege`/`luz`, `_temaBege()`/`_temaLuz()` e os especiais de UI (fundo bege da home, bolinha preta do andamento, cartão flutuante só p/ Creme/Papel); quem tinha salvo cai no Azul (migração na carga). A cor de pasta "bege" (`mapaCoresPasta`) NÃO é tema e ficou. `tema_test.dart` (7 temas) e `test/versao_test.dart` (3-way) verdes.
- **V0.1.196 — 2 temas claros do Nestwallet (Creme + Papel):** o usuário gostou dos temas v0.5.25 do Nestwallet e pediu os mesmos no Taskix. Novos `Modo.creme`/`Modo.papel` (claros, 9 temas): fundo bege `#F5F0E6`/off-white `#FAF8F5`, cartões brancos flutuantes, intervenções em PRETO (`kPretoCremePapel`: FAB/primária/tabs) + detalhe próprio (terracota `#C96F4A` no Creme, verde `#1E9E6A` no Papel) e títulos serifados (`SourceSerif` OFL em display/headline/title/AppBar/diálogo; corpo segue a fonte padrão). `_temaCremePapel()` reaproveita `_temaClaroCalis` + `copyWith`; anel da Muse: terracota no Creme, claro no Papel. `tema_test.dart` (9 temas) e `test/versao_test.dart` (3-way) verdes.
- **V0.1.195 — respostas de 1 toque em COLUNA vertical com respiro + fonte maior:** o pedido mudou da linha horizontal (V0.1.191/192) p/ **coluna vertical à esquerda**, cada chip no tamanho do seu TEXTO INTEIRO (sem elipse/espremer — era o problema de dividir a largura entre 2 chips lado a lado). `_sugestoes`: `Row` de `Flexible` elipsados → `Column(mainAxisSize.min, crossAxisAlignment.start)` de chips cujo `Text` faz `maxLines:2` sem `overflow.ellipsis`. **Mais respiro:** `SizedBox(height:8)` entre chips, `Padding` da coluna `right:8→14` (afasta do mic azul) e `bottom:2→10` (afasta da caixa). **Fonte:** 12.5→13.5 e ícone 14→16, padding do chip 10/6→13/8. Caixa de texto intocada (segue bottom-aligned); chips seguem no vão à altura do mic. Validado por render headless.
- **V0.1.194 — previsão 6:15 atualizada de madrugada (sem abrir o app):** o alarme guardava o texto do último app-open e amanhecia defasado. Novo `refresh_madrugada.dart`: alarme exato às **05:30** (auto-perpétuo, reagenda o próximo no `finally`, sobrevive a reboot via `rescheduleOnReboot`) busca `/tempo_notif` + reescreve os 3 slots 6:15; toggle off cancela a cadeia. Regra de slots extraída em `calcularSlotsTempo`/`proximaMadrugada` (puras, testadas em `refresh_madrugada_test.dart`; `agendarPrevisaoTempo` e o callback usam a mesma). `AndroidAlarmManager.initialize()` no `main`. `flutter analyze` limpo nos arquivos do recurso.
- **V0.1.193 — previsão 6:15 nunca mais amanhece em silêncio + notícia com escrita liberada:** (1) **App (`agendarPrevisaoTempo`):** o `_cancelarTempo()` vinha ANTES dos `zonedSchedule` — se o agendamento lançava (ex.: alarme exato negado), os alarmes bons da noite anterior já tinham ido embora e o dia amanhecia sem nada (sintoma de 06/11). Agora cada slot sobrescreve o antigo no agendar (sucesso troca, falha em `try/catch` preserva) e só os slots excedentes são cancelados — e só se ≥1 novo entrou. (2) **Servidor:** `noticias_positivas.json` nasceu com dono `root` (teste manual) e o serviço (`taskix`) não escrevia — notícia sumia em silêncio (best-effort); dono corrigido p/ `taskix`. `flutter analyze` limpo.
- **V0.1.192 — respostas de 1 toque mais coladas na caixa:** só ajuste fino pedido — o `bottom` do `Padding` da linha de sugestões foi 6→2 (ficam mais perto do `TextField`).
- **V0.1.191 — respostas de 1 toque: linha horizontal no vão à ESQUERDA do mic (ajuste do pedido):** a V0.1.190 pôs numa coluna vertical à direita, ainda em faixa acima da barra — não era o pedido. Agora são uma **linha HORIZONTAL à esquerda** (`Row` de chips `Flexible` que encolhem/elipsam antes de quebrar), colocada DENTRO da coluna da caixa, ACIMA do `TextField` → ocupam o espaço VAZIO que já existia acima da caixa (na altura do mic azul), pois a caixa é bottom-aligned e a coluna de botões é mais alta. A **caixa NÃO se move** (é o último filho do `Column`, bottom-aligned). `_sugestoes` saiu de cima do `_barraEntrada` e virou o 1º filho do `Column(Expanded)` que envolve o `TextField`. Validado por render headless.
- **V0.1.190 — respostas de 1 toque em COLUNA à direita + voz só do conteúdo:** (1) as respostas rápidas saíram da faixa horizontal LARGA acima da barra e viraram uma **coluna vertical encostada à direita** (uma abaixo da outra, alinhada com os botões), **SEM tocar na caixa de texto** (`_sugestoes`: `Align.centerLeft`+`Wrap` → `Column` com `crossAxisAlignment.end`, chips `maxLines:1` + `maxWidth:260`). (2) a **leitura por voz IGNORA os botões**: no streaming a voz corta no `[[` (início do `[[SUGESTOES]]`) e para de narrar dali (flag `_vozCortouSug`, resetada a cada envio) — `ChatActions.limpar` só removia `[[ACAO]]`; o `_semCarimbo` (toque no alto-falante) já removia SUGESTOES.
- **V0.1.189 — botão de microfone AZUL (enviar + responder por voz via Gboard):** o "segurar" (STT nativo) morre nas pausas do usuário e recomeça/perde frases. Solução pedida: ditar pelo **mic do Gboard** (lida bem com pausas) e um **3º botão (mic azul `Color(0xFF3B82F6)`)** na coluna da direita da barra de entrada, **acima do Anexar**, que **envia o texto ditado e força a resposta FALADA** (`_modoAudio = true; _enviar()` — espelha o enviar normal, que é `_modoAudio=false`). Reusa todo o caminho de voz existente (streaming fala em `_vozParag`). Fotos/anexo/segurar intactos.
- **V0.1.188 — "Previsão do tempo" ganhou SEÇÃO própria em Configurações:** na V0.1.187 o toggle ficou enterrado no fim da seção **"Backup"** e o usuário não achou. Agora é uma **seção própria "Previsão do tempo"** (ícone de nuvem) na lista de Configurações, visível de cara (entre "Barra de ferramentas" e "Nuvem"). Só reorganização de UI no `_ConfigSheet`; o agendamento (`LembretesService`/servidor) não mudou.
- **V0.1.187 — previsão do tempo diária às 6:15 (exceto domingo):** notificação local com a previsão de **Lajeado** — mín/máx, chuva do dia (janela início–fim) e chuva dos próximos 3 dias em mm. **Servidor:** `tempo.py` (`mensagens_notif`; passou a pedir `precipitation` horário p/ as janelas) + `GET /tempo_notif` autenticado (`app.py`), reusando o Open-Meteo. **App:** ao abrir, `ChatService.buscarTempoNotif()` + `LembretesService.agendarPrevisaoTempo()` reagenda os **alarmes locais exatos** das próximas **3 manhãs úteis** (conteúdo fresco a cada app-open; sem FCM/push/background). **Canal + ícone próprios** (`tempo_v1` + `ic_tempo` nuvem), distintos do lembrete rápido (📁). Toggle em Configurações → "Previsão do tempo (6:15)". Precisa do login (token do dono).
- **V0.1.186 — chat da Muse selecionável + botões na bolha; fix criar caixinha com busca ativa:** (1) a resposta da Muse virou `SelectableText` (segurar seleciona PARTE do texto); a linha de voz ganhou **Copiar tudo**, **Regerar** (ícone distinto do replay) e **Salvar nos Estudos**. A SUA mensagem mantém o menu de segurar. (2) criar caixinha com a lupa ativa limpa a busca (`projeto_screen._adicionar`) → a nova caixinha aparece (antes era filtrada e só surgia ao fechar a lupa).
- **V0.1.185 — "Respira + brilho" 2× mais rápida:** `MuseRespira` (topo da lista de conversas) teve a duração 3200→1600 ms (dobro da velocidade), a pedido do usuário. Só esse ajuste.
- **V0.1.184 — Muse ANIMADA (escolha do usuário):** o mascote ganhou vida (`lib/muse_blob.dart`). (1) **Topo da lista de conversas = "Respira + brilho" (sempre):** `MuseRespira` — escala pulsando devagar (1.0↔1.06, 3,2 s) + o anel neon pulsando (BoxShadow no acento do tema). (2) **Botão de enviar = "Pula" (só enquanto pensa):** `MusePula` dá pulinhos com squash/stretch (TweenSequence: translateY + scaleY, origem no pé) enquanto `_enviando`; ocioso fica estático, gravando vira vermelho + mic. Substituiu a ampulheta — o pulo É o indicador de "processando". O botão perdeu o degradê/clip (Clip.none p/ o pulo não ser cortado). Ambas respeitam `MediaQuery.disableAnimations` (reduzir movimento) e usam `AnimatedBuilder` (child cacheado, leve). Prévia aprovada via Artifact. `dart analyze lib`: sem erros novos.
- **V0.1.183 — 🐛 mensagem antiga reaparece na VOLTA à tela (display) — a causa que faltava:** o bug da V0.1.182 voltou, mas só **ao SAIR da conversa logo após enviar e VOLTAR antes da resposta chegar** (ficar na tela não reproduz; e a RESPOSTA vinha certa → o modelo recebeu o histórico certo). Era render/leitura, não ordenação do envio. **Causa:** o `ChatScreen.dispose` salva o `_conv` e pode se CRUZAR com o `anexarIa` (resposta em background), deixando o disco fora de ordem; e — o pulo do gato — **`ChatStore.listar()` (o caminho que a UI/`porId` usam) decodificava o disco mas NÃO reordenava as mensagens** (o sort da V0.1.182 ficou só no `_listarInterno`, usado pelos GRAVADORES). **Fix:** `listar()` E `_listarInterno()` agora reordenam as mensagens de cada conversa por `hora` (helper `_ordCrono`, estável; hora=0 legada no começo) — toda LEITURA sai cronológica, não importa como o disco ficou. Teste `chat_test.dart` ("LEITURA reordena conversa salva fora de ordem"). ⚠️ É fix de CLIENTE (display) → exige o APK novo; a defesa de servidor da V0.1.182 já fazia o MODELO ver certo (por isso a resposta vinha correta).
- **V0.1.182 — 🐛 mensagem antiga reaparecendo como a ÚLTIMA (ordem do histórico):** uma mensagem de DIAS atrás (ex.: carimbo 25/10 07:03) aparecia DEPOIS das recentes e virava a "última" enviada ao modelo — que respondia a ela como se fosse atual (ex.: "Combinado. Até amanhã." colado numa msg velha). **Causa:** o merge do histórico LOCAL (`ChatStore._mesclarMensagens`) fazia a união ANEXANDO as mensagens extras no FIM (não cronológico); uma msg reinjetada (resposta nunca entregue, corte de 120, save defasado) ia parar no fim. O proxy **preserva** a ordem que o app manda (não reordena) — então o defeito era no app. **Fix:** o merge agora REORDENA a união por `hora` (sort estável; só se todas têm carimbo válido, p/ não bagunçar conversas legadas) — `chat_test.dart` cobre. **Defesa no servidor (sem depender do APK):** `app.py` (`_montar_contexto`) também reordena `body.messages` por `hora` antes de montar o histórico — some mesmo no APK já instalado. Testes: `chat_test.dart` ("merge NÃO deixa mensagem antiga no fim").
- **V0.1.181 — ajustes do chat (fonte, barra, botão por modo, sugestões):** (1) **Status no topo:** fonte 13→14; "fala devagar" não escreve mais "Devagar" — vira só o **ícone de velocidade** ao lado (dentro do contorno). (2) **Atalho da Muse dentro do projeto** agora volta ao shell e abre a **ABA Muse** (com a barra inferior), em vez de empilhar a lista sem a barra — pontezinha `nav_bus.dart` (`abrirAbaMuse`) registrada pelo `HomeShell`. (3) **Barra inferior:** o rosto da Muse ficou **maior (32) e mais nítido** (`FilterQuality.high`; pílula 36px). (4) **Botão de enviar por MODO:** mostra o dot do modo atual (Calis/Geral/Projetos) em vez do rosto geral (`_modoAsset`); gravando=vermelho+mic, enviando=ampulheta. (5) **Respostas de 1 toque:** `_SUGESTOES` ganhou um EXEMPLO (few-shot) + um lembrete de RECÊNCIA no fim do bloco volátil do `app.py` (relógio) p/ o modelo emitir o bloco de forma mais consistente (a pipeline cliente/servidor estava correta; era adesão do modelo). `dart analyze lib`: sem erros novos.
  - **Fallback determinístico das sugestões (servidor, sem APK novo):** reforçar o prompt NÃO bastou — o modelo emite o bloco nas 1ªs mensagens e esquece depois. Agora, no `app.py` (`/chat` e `/chat_stream`), em QUASE TODA resposta (não só quando fecha com pergunta; pula resumo, erro e respostas <15 chars) o servidor **gera as 2 opções numa chamada curta e dedicada** (`_gerar_sugestoes`/`_com_sugestoes`; prompt focado só nisso, que o modelo obedece 100%) e anexa o bloco quando o modelo não emitiu — responde à pergunta OU dá continuações naturais (concordar/pedir detalhe/mudar foco). Como é só servidor, **vale no APK já instalado** (o app só lê o bloco). Testado: afirmação sobre treino → "Entendi, faz sentido | Como aplico isso?".
- **V0.1.180 — dot por MODO antes de cada conversa:** cada conversa na lista
  (`ConversasScreen`) ganhou um dot/avatar do seu MODO — **Calis** (personagem
  verde na barra fixa), **Geral** (azul com fones + balão) e **Projetos** (roxo
  de óculos com laptop `</>`) — arte do usuário em `assets/muse/modo_<calis|geral|
  projetos>.png` (recortados em círculo, 256px). Diferente do rosto geral da Muse
  (por tema): aqui a cor é do MODO (verde/azul/roxo), para identificar o modo de
  cada conversa num relance. `leading` da `ListTile` via `_modoAsset(conv.preset)`.
- **V0.1.179 — ajustes finos do chat (Muse no lugar certo):** (1) **Lista de conversas:** removida a foto da Muse ao lado de cada conversa (fica só no cabeçalho "Muse Spark"). (2) **Atalho da Muse dentro do projeto** abre a LISTA de conversas (`ConversasScreen`), não a última conversa — a única forma de cair direto na última é o App Shortcut (segurar o ícone do app). (3) **Botão de enviar = o ROSTO da Muse** (a mascote vira o botão; gravando = vermelho+mic, enviando = ampulheta). (4) **Status no topo:** tirada a foto ao lado; a frase inteira cabe (`FittedBox`) e ganhou um **CONTORNO na cor do tema** (border em `app.fab`) em volta de "Modo • Tamanho • Modelo". (5) **Modelo e Tamanho ESCONDIDOS no menu ☰:** viraram 1 item cada ("Modelo: X" / "Tamanho: Y") que abre um seletor (bottom sheet) sob toque, em vez de ficarem expandidos. `dart analyze lib`: sem erros novos.
- **V0.1.178 — rosto da Muse = a mascote (imagem) + anel neon por tema:** o `MuseBlob` deixou de ser o blob geométrico (CustomPainter) e passou a mostrar a **arte do usuário** — a personagem rosa de óculos com o tablet (`file_…png` na raiz) — como identidade da Muse na barra inferior, na lista de conversas, no título do chat e no atalho dentro do projeto. **Diferenciação por tema (ideia do usuário):** a IDENTIDADE (personagem rosa) é constante; o que muda é o **ANEL neon** (contorno), recolorido no acento de cada tema. Pipeline (fora do app): o anel azul embutido foi recolorido por HSV **só na banda do raio do anel** (preserva o glow premium; cinza dessaturado no Dark Game) e recortado em CÍRCULO (cantos transparentes → funciona no tema Claro), gerando 7 PNGs 256px em `assets/muse/muse_<tema>.png` (~110 KB cada). `MuseBlob` (`lib/muse_blob.dart`) virou `Image.asset` escolhendo o arquivo pelo `AppCores` atual, com `errorBuilder` de reserva (círculo no acento). Removidos os params `cor`/`halo` (asset é por tema). `dart analyze lib`: sem erros novos.
- **V0.1.177 — topo do chat: status no título + nome da conversa no menu:** o banner "Modo • Tamanho • Modelo" (com o rosto da Muse) subiu para o **TÍTULO da AppBar** (no lugar do antigo nome da conversa) — o corpo da conversa começa direto, sem banner, ganhando espaço no topo. O **NOME da conversa** virou o **cabeçalho do menu ☰** (1º item, desabilitado), seguido de "Buscar na conversa", "Nova conversa", etc. `chat_screen.dart` (`build`/`_conversa`). `dart analyze lib`: sem erros novos.
- **V0.1.176 — 🐛 CORRIDA no carregar() (perda de texto) + ajustes de UX:** (1) **⚠️ BUG GRAVE corrigido — perda de texto ao trocar de tema/uso:** `Storage.carregar()` não deduplicava chamadas CONCORRENTES. Desde a V0.1.173 a aba **Estudos** (`_EstudosTab`) chama `carregar()` no startup JUNTO com a `ProjetosScreen` — as duas rodavam o corpo em paralelo e criavam **listas internas SEPARADAS**; uma tela editava a lista A enquanto `salvar()` gravava a lista B → o texto digitado sumia (sintoma do usuário: trocou Terracota→Ônix e uma caixinha ficou vazia). Fix: `carregar()` agora compartilha um **future em voo** (`_carregamentoEmVoo`) — uma única leitura, uma única lista (invariante "mesma referência"). Teste de regressão em `backup_test.dart` (carga concorrente devolve a MESMA lista + edição persiste). (2) **Teclado não reabre sozinho** ao fechar o menu ☰/M tocando fora: `PopupMenuButton.onOpened` tira o foco da caixa (`FocusScope.unfocus`). (3) **Botão M (modo) com área de toque cheia:** o `PopupMenuButton` só capturava o tamanho do filho (a letrinha) — agora a área toda (48×48) é tocável; `_placaTopoMenu` largura 40→48. (4) **Mensagens da Muse mais largas** (maxWidth 0.82→0.9). (5) **Pílula de status** já subira na V0.1.175. (6) **Versão removida do topo** da home (ao lado de "Taskix") — já aparece em Configurações. `dart analyze lib`: sem erros novos; testes de proteção de dados + corrida verdes.
- **V0.1.175 — ajustes do chat (pílula, sugestões, scrollbar) + blob no projeto:** (1) **Pílula de status mais no topo:** padding acima reduzido (8→2) + topo da lista 12→6 — menos espaço em branco no topo do chat. (2) **Respostas de 1 toque = no máximo 2** (`QuickReplies.maxOpcoes` 3→2) e prompt do servidor (`_SUGESTOES` no `app.py`, reiniciado) reforçado p/ a Muse emitir o bloco em TODO turno que fecha com pergunta (regra permanente, "exatamente 2"), não só na 1ª resposta. (3) **Scrollbar contido:** a lista de mensagens virou `Scrollbar(controller: _scroll, child: ListView)` (a barra fica DENTRO da área de conversa); removida a `Scrollbar(thumbVisibility: true)` do compositor, que ficava sempre visível e "vazava" flutuando sobre o fundo (a caixa ainda rola internamente até 10 linhas). (4) **Muse dentro do projeto = blob:** o botão da Muse na AppBar do `ProjetoScreen` (ao lado do título/"ver como pastas") virou o ROSTO da Muse (`MuseBlob`, tingido no acento), no lugar do glifo antigo (`_BotaoTopo` perdeu o modo `destaque`, sem uso). `dart analyze lib`: sem erros novos; testes QuickReplies ajustados (máx. 2).
- **V0.1.174 — tema "Claro":** novo 7º tema (`Modo.luz`, rótulo **Claro**) com o visual dos mockups de redesenho que o usuário aprovou — fundo cinza-claro FRIO (#EEF1F6→#E6EBF2), cartões/caixinhas BRANCOS flutuando com sombra suave, texto quase-preto (#121418), acento AZUL (#2E6BFF), fonte sem serifa padrão do sistema (mesma linguagem da barra flutuante e da Muse). `AppCores.luz` (`cores.dart`) + `_temaLuz()` (`main.dart`, reusa `_temaClaroCalis`, roda em `ThemeMode.light`) + card BRANCO com sombra no home (`ehLuz` em `projetos_screen.dart`). ⚠️ O `name` do enum é **`luz`**, NÃO `claro` — `claro` é nome legado migrado p/ `azul` na carga; reaproveitá-lo faria o tema cair na migração. Os demais 6 temas seguem com suas cores (o `MuseBlob` já tinge no acento de cada um). Testes: `tema_test.dart` (7 temas; cada um constrói sem erro). `dart analyze lib`: sem erros novos.
- **V0.1.173 — barra flutuante + Muse minimalista + blob por tema + respostas de 1 toque:** redesenho na linguagem "flutuante". (1) **Shell de navegação** (`lib/home_shell.dart`, `HomeShell`): barra inferior FLUTUANTE (contorno próprio, descola do fundo) com 3 destinos — **Projetos** · **Muse** (centro) · **Estudos** — num `IndexedStack`; abrir um projeto/conversa empilha rota cheia (a barra some, foco na tela) e o voltar traz a barra. `main.dart` passa a abrir no `HomeShell`. **Removida a prateleira** de acessos rápidos (`_AcessosRapidos`) e a função **Recentes** (inútil na prática) de `projetos_screen.dart` (`_recarregarRecentes` virou no-op; glifos da prateleira removidos). (2) **Aba Muse = LISTA primeiro** (`lib/chat/conversas_screen.dart`, `ConversasScreen`): tocar em "Muse" abre a lista de conversas; tocar numa conversa abre o chat; o **voltar ← do chat retorna à lista** (antes não existia). `ChatScreen` ganhou `conversaId`/`iniciarNova` (a lista escolhe a conversa; sem eles cai no legado "última conversa" do atalho do launcher). (3) **Topo do chat minimalista:** só **← (voltar p/ lista)**, **☰** (TUDO num botão: buscar, nova, resumo, renomear, relatório, modelo, tamanho, fala) e **M** (modo Calis/Projetos/Geral — mostra a inicial do modo atual, tingida no acento; toca e troca). A antiga folha "Conversas" (`_abrirHistorico`) e os botões soltos de busca/histórico/modo saíram. O banner virou uma **pílula flutuante** central com o rosto da Muse + "Modo • Tamanho • Modelo". (4) **Blob por tema** (`lib/muse_blob.dart`, `MuseBlob` — `CustomPainter`, FORA de `lib/chat/` p/ a barra usar sem puxar o chat): o rosto da Muse (esfera vítrea + "fones" + olhos) assume a cor de acento de CADA tema (`AppCores.fab`), como os glifos; sem asset novo. Usado na barra, na lista e na pílula. (5) **Respostas de 1 toque:** quando a Muse fecha com pergunta, o proxy emite `[[SUGESTOES: a | b | c]]` no fim (bloco estático no `app.py`, `_SUGESTOES`; só não-resumo); o app mostra como chips acima da caixa (`QuickReplies.extrair` em `chat_actions.dart`; stripping no `_semCarimbo`, pega bloco parcial no stream). Latência desprezível (vem no fim do streaming, sem chamada extra). (6) **`ProjetoScreen` ganhou `embutido`/`onVoltarNaRaiz`**: a aba Estudos embute o projeto reservado "Estudos" (modo pastas) com segurança — nunca sai da rota (voltar na pasta→grade; na grade→troca p/ aba Projetos), "Excluir" some, e os FABs ficam `heroTag: null` (evita colisão de Hero com um ProjetoScreen empilhado). Testes: `chat_actions_test.dart` (QuickReplies). `dart analyze lib`: sem erros (warnings/infos pré-existentes).
- **V0.1.172 — "Feito" na notificação + alarmes que abrem a Muse perguntando + resumo semanal:** (1) **Botão "Feito ✓"** na notificação do lembrete (cancela e tira dos pendentes sem abrir o app; o 3º botão vira ele no lugar do "+24 h" — o backup semanal mantém os 3 snoozes e não tem Feito, p/ nunca matar a série; série recorrente nunca é cancelada pelo Feito). (2) **Alarmes inteligentes**: bloco de lembrete aceita `| abrir=coach|projetos|geral | dizer=<pergunta>` (proxy ensinado no `_ACAO`); tocar no corpo abre a Muse naquele modo e **envia a pergunta sozinha** (conversa nova; roteamento via pedido em prefs+notify, snooze preserva o payload). (3) **Resumo semanal** (servidor, sem APK): `resumo_semanal.py` (1x/semana, domingo 06–22h, estado por semana ISO) injeta o fechamento da semana (treinos, joelho se mencionado, leitura, foco seguinte) quando conecta com o assunto. Testes: `lembretes_muse_test.dart` (payload/Feito) + 3 de abrir/dizer no `chat_actions_test.dart` + `tests_resumo_semanal.py`.
- **V0.1.171 — caixa da Muse não joga p/ o fim ao tocar/editar no meio:** `onTap` e
  `onChanged` do TextField chamavam `_rolarCaixaFim()` incondicionalmente — tocar num
  trecho no meio de mensagem longa (ou digitar nele) rolava a caixa até a última linha
  e escondia o trecho. Agora o fim só é acompanhado quando o cursor está no fim
  (`extentOffset >= text.length`, que é o caso do ditado e da digitação normal);
  editar no meio deixa o scroll onde está (o próprio campo revela o cursor).
  Regra registrada no comentário do `_rolarCaixaFim`.
- **V0.1.170 — voltar dentro de pasta retorna à grade:** projeto aberto "em modo pastas"
  (ex.: Estudos) ganhava `PopScope` na `ProjetoScreen`: o 1º voltar do sistema, estando
  dentro de uma pasta, volta À GRADE de pastas — só o 2º voltar sai para a lista
  (`canPop: _modoPastas || !modoPastasInicial || _saindo`; `_saindo` libera o pop real
  da exclusão do projeto, senão o veto o seguraria). Sem `modoPastasInicial`, o voltar
  sai direto como antes. Teste em `test/voltar_pastas_test.dart` (2 testes).
- **V0.1.169 — botão de ENVIAR em degradê (ideia "C" do usuário, galeria de mockups):** o
  `FloatingActionButton` do compositor da Muse virou um botão redondo em **degradê** derivado do
  acento do tema (`Color.lerp(app.fab, white/black)` → claro→escuro; `fabIcone` no ícone), via
  `Material`+`Ink`+`InkWell` (gravando = vermelho sólido). Tirou o especial-case do tema Bege (o
  degradê sai do `fab` de cada tema). Mantido: caixa de texto sempre visível, anexo (+, imagens via
  ImagePicker) e o segurar-pra-ditar. `flutter analyze` do arquivo: No issues.
- **V0.1.168 — LEMBRETES RECORRENTES (diário/semanal):** a Muse agora pode criar lembrete que
  REPETE. **App (`lembretes.dart`):** `Lembrete` ganhou `recorrencia` ('none'|'diario'|'semanal')
  + `repetindo`/`rotuloRecorrencia` (JSON compatível com antigos); `agendar(texto, daqui,
  {recorrencia})` usa `matchDateTimeComponents` (`.time` diário / `.dayOfWeekAndTime` semanal — mesmo
  mecanismo do backup semanal); `pendentes` mantém os recorrentes (âncora no passado, mas ativos); a
  lista "AGENDADOS" mostra "🔁 todo dia 08:00". **Ação (`chat_actions.dart`):** parse de `repete`
  (diario/semanal) e recorrência pro serviço via closure (typedef `AgendarLembrete` intacto → testes
  não quebram); confirmação "⏰ … (repete todo dia 08:00)". **Proxy (`app.py`, reiniciado):** `_ACAO`
  ensina `| repete=diario|semanal` + "você PODE criar recorrente agora". `flutter analyze` limpo (só
  o warning pré-existente de `projetos_screen.dart:806`).
- **V0.1.167 — copiar não abre mais o teclado + doc do experimento GPT-5.6 Luna:** (1) **Bug:** ao
  Copiar uma mensagem (menu de ações), o teclado reabria sozinho — o bottom sheet, ao fechar,
  devolvia o foco à caixa. Fix: `FocusScope.of(context).unfocus()` no início de `_acoesMensagem`
  (o "Editar" refoca de propósito depois). (2) **Doc (sem código):** `MUSE.md §8` ganhou o
  experimento do **gpt-5.6-luna** — como o muse-spark, só fala a **Responses API** (`chat/completions`
  → 400 ModelProtocolUnsupported → fallback DeepSeek); custo ($0,20/$1,20, até + barato que o flash);
  comparação Muse (DeepSeek igual/melhor p/ coach; Luna + enxuto). Ver [[reference_opencode_zen_responses_api]].
- **V0.1.166 — "Tentar de novo" + "Editar e reenviar" no chat + reverte o ícone de teclado:**
  (1) **Reverte o ícone de teclado da V0.1.165** (redundante — tocar na caixa já abre o teclado;
  pedido do usuário). (2) **Tentar de novo / Editar** no `_acoesMensagem` (long-press na bolha, agora
  recebe `(ChatMessage, idx)`): **Tentar de novo** só na ÚLTIMA mensagem se for resposta da Muse
  (`_regenerar`: remove a resposta antiga, reenvia o MESMO histórico via `_escutarStream` → resposta
  nova, que varia pela persona "VARIE DE VERDADE" + temperatura); **Editar e reenviar** só na sua
  última mensagem (`_editarMensagem`: devolve o texto p/ a caixa sem os carimbos de anexo/imagem,
  remove a msg + o que veio depois; ao enviar, a Muse responde à versão corrigida). Ambos bloqueados
  durante um envio. Limitação: regenerar/editar um turno que tinha imagem perde a imagem (só o texto).
- **V0.1.165 — atalho "ditar no teclado" (pausas longas):** botão de teclado
  (`Icons.keyboard_outlined`) na coluna do compositor da Muse, acima do anexar
  (`chat_screen.dart`). Chama `_ditarNoTeclado()`: foca a caixa + abre o teclado
  (`SystemChannels.textInput 'TextInput.show'`) p/ o usuário usar o **MIC do próprio
  teclado** (Gboard) — reconhecimento contínuo que aguenta pausas longas, ao
  contrário do segurar-enviar (recognizer one-shot do app, que corta em pausa
  curta — ver [[feedback_taskix_ditado_pausa_zona_morta]]). Na 1ª vez por sessão,
  `_snack` aponta onde fica o mic. Só UI; não mexe no recognizer do app.
- **V0.1.164 — versão em Configurações + guardrail de versão (nenhuma IA se perde):** (1) **Número da
  versão em Configurações:** `appVersao` na MESMA linha do título "Configurações", em fonte menor
  (12px) e cor suave (`projetos_screen.dart`, sheet de config). (2) **Guardrail anti-dessync:**
  `test/versao_test.dart` ganhou um 3º teste que amarra o `pubspec` à **entrada mais nova** do
  changelog (`- **V0.1.N` em §6) — antes só comparava `versao.dart`↔`pubspec` e deixou passar o furo
  da V0.1.163 (commits/changelog em 163, pubspec parado em 162). Agora bumpar sem a entrada do
  changelog (ou vice-versa) **falha o CI**. §12 reescrito: versão nos TRÊS lugares com o mesmo N.
  (3) Corrigido o dessync da V0.1.163 (pubspec 0.1.162→0.1.163).
- **V0.1.163 — voz configurável + versão gerada:** (1) **Voz na UI:** `VozController`
  (`lib/voz_config.dart`, `voz_velocidade_v1` 0.85–1.25 + `voz_id_v1` dii/faber) com seção
  "Voz da Muse" nas Configurações (slider de ritmo + Feminina/Masculina) e **"Fala devagar"
  por conversa** (menu ⋮, `Conversa.falaDevagar`, soma +0.16 ao lengthScale). On-device aceita
  velocidade por pedido (o isolate recria o motor sem derrubar a fila); faber pula o on-device
  e o `/tts` usa o modelo faber + `--length_scale` (faixa 0.7–1.4); fallback `flutter_tts`
  acompanha o ritmo. (2) **Versão gerada:** `lib/versao.dart` sai do `version:` do pubspec
  (`dart tool/gerar_versao.dart`, CI gera a cada build) + `test/versao_test.dart` trava —
  fim do dessync (V0.1.159 vs 0.1.162). (3) **Ações por voz no chat:** bloco
  `[[ACAO:lembrete|nota...]]` (proxy `_ACAO`, coach/geral/projetos) + `lib/chat/chat_actions.dart`
  (parse/execução/limpeza, máx. 2 por resposta, sem executar parcial) interceptado no reply
  final (`_rodar`/`enviar`, SnackBar de confirmação); `test/chat_actions_test.dart`.
- **V0.1.162 — reverte on-device + pronúncias (Schopenhauer no início / fati / nietzschiano):**
  (1) **VOZ:** o `onDevice` da v0.1.161 PIOROU no aparelho do usuário (cortava até ao respirar) →
  **revertido** (volta ao reconhecedor em rede da v0.1.160, que era o melhor estado do recognizer do
  app). Conclusão: o reconhecedor nativo one-shot do `speech_to_text` NÃO alcança o ditado contínuo do
  Gboard (motor SODA). Para pausas bem longas, o caminho é o **mic do próprio Gboard** na caixa de
  texto (tocar na caixa → mic do teclado). (2) **PRONÚNCIA — "Schopenhauer" na 1ª palavra saía errada
  (r fraco) e no meio certa:** causa = quando a síntese do 1º trecho vinha vazia (Piper frio), o
  fallback do **flutter_tts** falava `_vozTextos[i]` **CRU, sem `_normalizarFala`** (chat_screen.dart
  `_vozPlay`). Fix: normalizar também nesse fallback. Diagnóstico feito rodando o **espeak-ng** da VPS
  (`-x`): "Schopenhauer" cru → `sS,upyn^aU'er` (fraco) vs "chopenrráuer" → `...R'...` (R forte). (3)
  **Novas pronúncias** nos DOIS dicionários (cliente `_normalizarFala` + servidor `PRONUNCIA_FALA` em
  `/opt/taskix-chat/app.py`, serviço `taskix-chat` reiniciado): `fati→fáti`,   `nietzschiano→nitiano`,
  `nietzscheano→nitiano` (verificado no espeak: `fáti`=`f'ati`, `nitiano`=`n,iti'&~nU`).
- **V0.1.161 — voz on-device (estilo Gboard) + botões maiores + voltar terracota + recomeçar fala:**
  (1) **VOZ:** relato "no Gboard consigo pausar e continua captando". O Gboard usa reconhecimento
  **ON-DEVICE contínuo** (não encerra a cada silêncio curto); ativado `SpeechListenOptions.onDevice`
  (`_onDevice=true`) no `_ouvirUmaVez`. **Fallback seguro:** se o aparelho não tem o modelo pt_BR
  offline (erro permanente) ou só dá erro sem captar nada (4×, contador `_errosOnDeviceSemTexto` que
  ZERA a cada texto captado → não rebaixa um on-device que funciona), desliga o on-device e segue na
  REDE sem interromper. (2) **BOTÕES MAIORES:** projeto `_BotaoTopo` 40×34/glifo22 → 44×40/glifo26;
  Muse `_placaTopo`/`_placaTopoMenu` 34×34/ícone20 → 40×40/ícone24 (seta do modo 22→26). (3)
  **VOLTAR da Muse** agora é `_placaTopo` (ghost na cor de ACENTO/terracota) em vez do back branco
  padrão — mesmo botão fecha a busca no modo busca. (4) **RECOMEÇAR A FALA:** na bolha da Muse, à
  ESQUERDA do alto-falante, botão `Icons.replay` (`_recomecarFala`) que toca a mensagem do INÍCIO
  mesmo se já tocando/pausada; o alto-falante segue tocar/pausar (segurar = parar).
- **V0.1.160 — ditado tolera pausa curta DE VERDADE + botões ghost:** (1) **VOZ (bug do usuário:
  pausa de 1–2s truncava a fala):** a v0.1.159 só recomeçava no status `done`, mas com
  `cancelOnError:false` o reconhecedor nativo MORRE numa pausa curta (no-match/speech-timeout) SEM
  emitir `done` → `_aoStatusStt` não recomeçava e a captação ficava numa **zona morta** até o vigia
  (6s). Fix em `chat_screen.dart`: `_aoErroStt` no caso transitório agora REABRE a escuta na hora
  (`_reabrirVoz`: cancela o estado preso que o `cancelOnError:false` deixa, guarda o parcial em
  `_textoBase`, re-`listen`; debounced por `_reabrindoVoz`); e o vigia caiu de **6s→3s** (backstop).
  Pausar p/ respirar não corta mais. (2) **BOTÕES GHOST (escolha do usuário na galeria-Artifact,
  tema Terracota):** topo da **Muse** deixa de ser plaquinha preenchida (reverte 157/158) → GHOST na
  cor de **ACENTO** do tema (terracota no Terracota; branco é só home/projeto) via
  `_placaTopo`/`_placaTopoMenu` sem caixa/borda; **seletor de MODO = só a seta** (▾, o modo aparece
  marcado dentro do menu). Topo do **PROJETO**: `_BotaoTopo` ganha `destaque` — **Muse = chip de
  acento** (ação principal; glifo em `fabIcone`), os outros ghost na cor de texto (`textoUI`). Home
  inalterado (já era ghost). Analyze/dart não rodam na VPS → checagem manual + build no CI.
- **V0.1.159 — ditado à prova de pausa + vigia anti-mic-morto:** lido o fonte do
  plugin (7.5.0): o Android impõe pausa de 1–3s e pode encerrar a sessão SEM status
  (mic morto com botão vermelho). Blindagem: (1) retry do `listen` em 1s se falhar;
  (2) vigia a cada 2s — 6s sem evento com gravação ativa = `cancel` + recomeço;
  (3) trilha de `Diagnostico` (só metadados: status, tamanhos, erros — sem o texto
  ditado) p/ investigar no aparelho via Relatório de erros. Medos/inseguranças nos
  treinos documentados em `pessoal.md` da Muse (só VPS, sem restart).
  Se o stream falhar ANTES de qualquer frase, cai no envio normal (`enviarNaConversa`, robusto). O
  toque manual no alto-falante continua em **clipe único liso**. `/chat` segue intacto (reserva).
- **V0.1.158 — topo do chat igual ao de dentro do projeto:** plaquinhas deixam de ser
  preenchidas e viram fundo escuro `#0C0C0D` + borda `#2A2A2B` + desenho na cor de
  acento do tema (via `IconTheme`, sem cor fixa nos Icons) — mesmo estilo das de
  dentro do projeto.
- **V0.1.157 — topo do chat Preenchido:** botões do topo (voltar, lupa, modo,
  conversas, menu ⋮) viram plaquinhas preenchidas na cor de acento do tema +
  desenho branco (ideia 02 da galeria). `_placaTopo` (toque) e `_placaTopoMenu`
  (menus modo/⋮ via `child:`, sem o IconButton de 48px que estouraria os 34px).
  Título segue texto (nome da conversa, dinâmico).
- **V0.1.156 — pronúncias schopenhauer/nietzsche/haha:** `schopenhauer`→"chopenrráuer",
  `nietzsche`→"níti", `haha`→"rá rá rá" nos DOIS lados (proxy + on-device; MUSE.md §4).
  Galeria `muse-topo/` com 36 sugestões p/ a barra do chat (só visual).
- **V0.1.155 — ditado não apaga + banner com modelo + caixa WhatsApp:** (1) Pausa no
  ditado apagava tudo: parcial vazio de fim de sessão zerava a caixa e o restart
  comitava o vazio como base. Fix: parcial vazio ignorado + resultado nunca encolhe o
  texto + sem restart duplo (`_stt.isListening`). (2) Banner do chat agora mostra
  `Modo • Tamanho • Modelo` (ex.: "Modo Calis • Curto • Caprichado"), centralizado.
  (3) Caixa estilo WhatsApp: `maxLines` 5→10 com `Scrollbar` sempre visível (corta pelo
  topo, 10 linhas visíveis). (MUSE.md §6 atualizado.)
- **V0.1.154 — bege/enviar preto + topo unificado + prateleira maior:** (1) tema Bege:
  botão de enviar PRETO (fundo `#000`, ícone branco; gravando segue vermelho). (2) Os 5
  botões do topo do projeto (Muse, Pastas, PDF, Copiar, Excluir) usam a plaquinha em
  TODOS os temas (fundo escuro fixo + desenho na cor de acento do tema via `app.fab`;
  helper `_botaoTopo` removido). (3) Prateleira: glifo 26/32→30/36 SEM aumentar a caixa
  (padding 4/5→2/3, gap 3→2 — validado nos testes de widget).
- **V0.1.153 — plaquinhas do topo mais largas:** `_BotaoTopo` 34→40px de largura
  (altura 34 mantida).
- **V0.1.152 — botões nº 04 terracota no topo do projeto:** no tema Terracota, os 5
  botões da parte superior direita (Muse, Pastas/Abas, PDF, Copiar, Excluir) viram
  plaquinhas fundo escuro `#0C0C0D` + desenho terracota (ideia 04 da galeria
  `topo/`); demais temas seguem com IconButton padrão. `_BotaoTopo`/`_TopoPainter`
  (`CustomPainter`, geometria 96x96 dos SVGs; "PDF" via `TextPainter`). Sem
  dependência nova.
- **V0.1.151 — fala de contagens + fim do X lateral:** (1) contagens hifenizadas de 1
  dígito ("4-7-8", "4-4") viram "4, 7, 8" na FALA (pausa curta, sem "menos") nos DOIS
  lados; restrito a 1 dígito p/ preservar datas, telefones e intervalos.
  (2) Removido o X à esquerda da caixa durante o ditado (estreitava a caixa): agora
  TOCAR na caixa para a gravação mantendo o texto (dica no hint); enviar segue
  concluindo e enviando.
- **V0.1.150 — desenhos da prateleira maiores:** glifo 24/28→26/32 (máximo que cabe na
  altura fixa 58/68 sem overflow — validado nos testes de widget). Galeria `topo/` com
  30 sugestões p/ os botões de dentro do projeto (só visual, nada implementado).
- **V0.1.149 — barra reorganizada:** coluna à direita com ANEXO pequeno (32px, ícone 20)
  em cima + ENVIAR grande (FAB normal 56px, ícone 28) embaixo; caixa de texto com
  `minLines: 3` p/ acompanhar a altura total. Anexar desabilita gravando/enviando; X de
  cancelar segue à esquerda durante a gravação. (MUSE.md §6 atualizado.)
- **V0.1.148 — pronúncias hmm/clean/and:** `hmm`/`hm`→"hum" (só o som do "m", sem dizer
  "emi"), `clean`→"clin", `and`→"end" nos DOIS lados (`PRONUNCIA_FALA` no proxy +
  `_normalizarFala` no app). `\b` protege `WhatsApp`/`Android`.
- **V0.1.147 — falante pausa/retoma + sem crash:** o botão do alto-falante na resposta
  agora PAUSA de verdade e RETOMA do mesmo ponto (player.pause/resume; trecho de fallback
  do TTS é re-falado). Segurar o botão PARA de vez. Causa do "Taskix parou": `speak`/`play`/
  `pause`/`resume`/`stop` sem try/catch (race no Android = exceção não-tratada) + toques
  duplos concorrentes — tudo blindado (`_trocandoVoz`, try/catch com `Diagnostico.registrar`)
  e pausa automática ao sair do app. Botão maior (18→26, área 4→10).
- **V0.1.146 — voz on-device em isolate + relatório de erros:** síntese sherpa sai da
  thread da UI (fim do ANR/travamento ao ouvir) + `Diagnostico` (buffer local, menu ⋮ →
  "Relatório de erros": enviar/compartilhar/limpar) + aquecimento mais cedo do Muse.
- **V0.1.145 — acessos com desenho 05 da galeria:** caixinhas RECENTES/ASSISTENTE/ESTUDOS
  viram fundo escuro fixo (`#0C0C0D`) + desenho traçado na cor de acento do tema (`app.fab`,
  então cada tema pinta com a sua cor). `_GlifoAcesso`/`_GlifoPainter` (`CustomPainter`,
  mesma geometria 96x96 dos SVGs): relógio, robô com tiara de telemarketing, livro aberto.
  Sem dependência nova. Medida anti-overflow: glifo 24/28 + padding 6/8 (altura fixa 58/68).
- **V0.1.144 — Muse abre sem flash:** pré-aquece o histórico (`ChatStore.aquecer()` no start
  do app) + cache em memória de `listar()` validado pelo string do disco (só leitura; gravadores
  seguem lendo o disco) — a 1ª abertura não pisca ~1s no loading.
- **V0.1.143 — transcrito não volta após envio:** o `stop()` entrega um onResult final DEPOIS
  de limpar/enviar e ele repovoava a caixa vazia (aparecia no meio da resposta da Muse).
  Fix: `_sessaoVoz` — cada segurar gera id novo, cada parada invalida; onResult/status com
  id velho são descartados (o final dentro da janela de 350ms ainda vale).
- **V0.1.142 — ditado longo não corta:** o recognizer parava sozinho em pausa (~3s) ou teto
  de sessão e o texto truncava no meio da frase (`cancelOnError:true` + sem restart +
  sobrescrevia `_ctrl.text`). Fix: ditado CONTÍNUO — `listenFor:120s` + `pauseFor:8s` (em
  `SpeechListenOptions`) + `cancelOnError:false`; `_aoStatusStt` recomeca sozinho acumulando
  em `_textoBase`; `_paradaManual` distingue sistema (recomeça) de usuário (enviar/X/limpar).
- **V0.1.141 — X limpar + atalho Muse sem fantasma:** (1) X dentro da caixa (`suffixIcon`,
  `ValueListenableBuilder`) limpa texto+anexo+imagens; se gravando, para sem enviar e mantém
  o foco. (2) Segurar o ícone → Muse: mostrava a lista de projetos por 1-2s com fantasma do
  chat (cold start + push). Fix: `_museAberto` vira loading (`setState` imediato + body troca
  p/ `CircularProgressIndicator`) até o `ChatScreen` empilhar.
- **V0.1.140 — caixa acompanha o ditado:** o TextField 1→5 linhas ganhava scroll interno mas a
  atualização programática (`_ctrl.text = ...`) não descia sozinha — após 5 linhas o texto novo
  ficava escondido embaixo. Fix: `ScrollController` próprio (`_caixaScroll`) + `_rolarCaixaFim`
  (jump ao fim) a cada parcial do ditado, no `onChanged` e no `onTap`.
- **V0.1.139 — gravar de 1ª + teclado não cobre:** (1) Some o snack "voz offline pronta" (vira
  pré-aquecimento silencioso em `initState` p/ STT+TTS); `_micStart` dá feedback imediato
  (vermelho na hora, antes do `initialize`) — 1º segurar já grava, sem 2º clique. (2) Teclado/
  caixa crescendo escondia o fim: `didChangeMetrics` + foco + `onTap/onChanged` chamam
  `_rolarFim` (ditado usa `instantaneo`), última mensagem fica acima do teclado/caixa.
- **V0.1.138 — segurar voltando a abrir o mic:** regressão da V0.1.137 — o `tooltip:` posto no FAB
  (`Parar de ouvir/Enviar`) faz o `Tooltip` consumir o long-press e o `onLongPressStart` do
  `GestureDetector` nunca disparava (a própria V0.1.137 avisava "sem tooltip"). Fix: SEM tooltip
  no FAB + `behavior: translucent` + ícone volta a `mic` gravando / `send` parado.
- **V0.1.137 — voz longa não envia sozinha:** gravação TRAVADA (segurar inicia, soltar NÃO para).
  Causa: a caixa crescia e o FAB deslocava de baixo do dedo → `onLongPressEnd/Cancel` → envio
  parcial. Fix: `Row(end)` ancora o botão embaixo + `End/Cancel` viram no-op; concluir é TOQUE
  no enviar, X cancela mantendo o texto p/ editar. Remove `_micSegurando`.
- **V0.1.136 — pronúncias app/foram:** `app`→"ép", `apps`→"éps", `foram`→"fôram" nos DOIS lados
  (`PRONUNCIA_FALA` no proxy + `_normalizarFala` no app). `\b` protege `WhatsApp`.
- **V0.1.135 — BOTÃO ÚNICO (toque=enviar / segurar=voz):** mic e enviar viraram um só. Toque curto
  envia o texto digitado (resposta em texto); SEGURAR grava por voz e, ao soltar, envia + resposta
  FALANDO (voz→voz). Auto-play passa a seguir o método de entrada (sem modo-áudio-toggle nem
  auto-enviar-por-pausa, removidos). Ver MUSE.md §6.
- **V0.1.133/134 — pronúncias + botão de GRAVAÇÃO no app:** arrego→"arrêgo", kg→"quilos",
  despedidas naturais, auto-enviar 0,4s. **V0.1.134:** botão 🎤 push-to-talk na barra de entrada
  (`speech_to_text`, voz nativa do Android/Google = instantânea; `_micStart`/`_micStop`; segura-fala-
  solta-envia). Mantém o botão de enviar manual. Perm. RECORD_AUDIO + queries RecognitionService.
- **V0.1.132 — ajustes + 📘 DOC MESTRE `MUSE.md`:** (1) velocidade da fala −2% (length_scale 1.02→
  **1.04**, nos DOIS lados: `vozes/pt_BR-dii-high.onnx.json` no proxy + `_lengthScale` em
  `tts_ondevice.dart`); (2) **auto-enviar** por voz mais rápido (1500→**600 ms**); (3) sono **sexta e
  sábado** mais tarde (sinal ≥21:30, enfático ≥22:00; seg-qui inalterado; `_nivel_sono` no `app.py`);
  (4) perfil: +2 halteres de 2 kg (`conhecimento/perfil.md`); (5) pronúncia **halter→"altér"**,
  **halteres→"altéres"** (nos dois lados); (6) **nome sem pausa de vírgula** ("boa noite, Vinícios" →
  fala "boa noite Vinícios"; regex nos dois lados). (7) **Criado `MUSE.md`** (raiz do repo): guia
  COMPLETO p/ qualquer IA/agente — voz/repo/download, onde mudar VELOCIDADE e PRONÚNCIA (sempre 2
  lugares), sílaba tônica, Dictate+auto-enviar, memória/conhecimento/modos, checklist de contribuição.
  **➜ Ao mexer na Muse, comece pelo `MUSE.md`.**
- **V0.1.131 — VOZ ON-DEVICE (sherpa-onnx, offline):** a síntese sai da VPS de 1 vCPU (gargalo dos
  ~7s) e vai pro PRÓPRIO CELULAR. `lib/chat/tts_ondevice.dart` (`TtsOnDevice`): baixa 1x o modelo
  dii (`vits-piper-pt_BR-dii-high.tar.bz2`, ~67 MB, do release tts-models do sherpa-onnx), extrai
  (`archive`: BZip2+Tar → `extractArchiveToDisk`) p/ `<docs>/tts_dii/`, carrega `OfflineTts` (vits,
  lengthScale 1.02). `sintetizar()` → WAV (Float32→PCM16). A fila de voz tenta on-device primeiro
  (`_sintetizarTrecho`); se não pronto/falhar, cai no `/tts` da VPS (reserva). Normalização de
  pronúncia replicada no cliente (`_normalizarFala`: NxM→"N de M", bike→báik, delay→delei, rep→…)
  porque on-device não passa pelo servidor. `preparar()` ao ligar o modo áudio / tocar o alto-falante
  (download em 2º plano; até ficar pronta usa o servidor). **Build:** deps `sherpa_onnx`+`archive`;
  `abiFilters = arm64-v8a, armeabi-v7a` no build.gradle.kts (sem x86 p/ não inflar o APK). ⚠️ Síntese
  no isolate principal (jank leve ~0,5-1s/parágrafo; corre adiantada à fala). Modelo NÃO embutido (baixado).
- **V0.1.130 — vão de linha curta + auto-enviar por voz:** (1) trecho de voz só é falado quando o
  parágrafo fecha E tem ≥80 chars — uma 1ª linha/título curto JUNTA com o próximo numa fala só (antes
  "secava" e dava vão grande antes do 2º parágrafo); removido o `_primeiroChunkVoz`. (2) **Auto-enviar
  no modo áudio** (`_aoDigitarVoz` + `_autoSendTimer`): ao ditar pelo teclado de voz (Dictate/Whisper/
  Gboard), quando o texto para de mudar por ~1,5s (soltou o mic), ENVIA sozinho → semi-conversa
  hands-free (dita→envia→responde falando). App não recebe o evento do mic do teclado; por isso é
  por PAUSA. Só no modo áudio; fora dele, envio normal no botão.
- **V0.1.129 — fila de voz PRODUTOR-CONSUMIDOR (mata os vãos):** o bug era a fila sintetizar o
  próximo trecho só DEPOIS que o atual acabava de tocar → vão de ~2-3s entre frases/parágrafos, e o
  replay sintetizava a mensagem INTEIRA antes de tocar (~10s em resposta longa). Agora dois workers:
  `_vozSintese` (sintetiza um trecho por vez, ADIANTADO) + `_vozPlay` (toca em ordem). Como o Piper é
  5× realtime, o próximo fica pronto antes de o atual acabar = sem vão. **Replay (`_falar`) agora toca
  por PARÁGRAFO** (começa após o 1º, não a msg toda). Pronúncia: +delay→"delei".
- **V0.1.128 — início + sem vão:** a 1ª FRASE sai imediatamente (`_primeiroChunkVoz`, início ~1s em vez
  de esperar o 1º parágrafo fechar; costuma ser saudação) e `_bombearFila` faz PREFETCH do áudio do
  próximo parágrafo enquanto toca o atual (acaba o vão entre parágrafos). ⚠️ Limite físico: em resposta
  curta/rápida o texto termina antes de a voz conseguir sair (síntese leva ~1s); overlap real só em
  respostas longas. Reduzir mais = manter o Piper residente (não feito: custa RAM na VPS).
- **V0.1.126 — STREAMING (fala enquanto escreve) + modo áudio por frase:** novo endpoint
  **`/chat_stream`** (SSE) no proxy: `_montar_contexto` (prompt COMPARTILHADO com `/chat`) +
  `_call_gateway_stream` (gateway com `stream:true`) emite FRASES conforme gera; o app
  (`ChatService.enviarStream`/`MuseEvent`) consome no serviço (sobrevive ao voltar) e salva via
  `anexarIa` ao terminar. A tela mostra a resposta AO VIVO (`_bolhaStream`) e, no modo áudio, fala
  **por PARÁGRAFO** (V0.1.127: `MuseEvent.fimParagrafo`; `/chat_stream` marca `p` quando há linha em
  branco — `_cortar_frase` com lookahead). Falar por parágrafo (não por frase) dá entonação de
  PERGUNTA correta + sem vão interno; só pausa (natural) ENTRE parágrafos. Começa após o 1º parágrafo.
- **V0.1.123-125 — afinação da voz dii:** +velocidade (`length_scale` 1.10→1.02), carimbo de
  data/hora NÃO vaza mais (servidor `_sem_carimbo` + app `_semCarimbo`, some da escrita e da fala),
  pausa de ponto curta (`--sentence_silence 0.05` ≈ vírgula), parágrafos colados na fala (`\n+`→espaço),
  e a leitura voltou a ser **1 clipe** (prosódia natural, sem emendas). Dicionário de **pronúncia**
  (`PRONUNCIA_FALA` no proxy; ex.: bike→"báik") — só afeta a fala, não a escrita.
- **V0.1.122 — voz feminina dii + modo áudio + leitura por frase:** (1) **Voz:** o `/tts` do
  proxy passou do **faber (masculino)** para a **dii** (FEMININA pt-BR, comunidade
  `csukuangfj/vits-piper-pt_BR-dii-high`, em `/opt/taskix-chat/vozes/`), com **`length_scale 1.10`**
  no `.onnx.json` (~10% mais lenta, sem robotizar); faber vira **reserva** (`PIPER_VOZ_FALLBACK`).
  Edge segue bloqueado (403) e Kokoro foi descartada (RTF>1 em 1 vCPU). (2) **Modo áudio
  (`_modoAudio`):** SEGURAR o botão enviar alterna — o ícone vira 🎤 e a resposta da Muse **toca
  sozinha** (semi-conversação: você dita no Gboard, ela responde em texto+voz). (3) **Leitura por
  FRASE (streaming):** `_falar` quebra a resposta em frases (`_dividirFrases`, corta após .!? +
  espaço), toca a 1ª assim que chega e **prefetcha** a próxima durante a reprodução (início ~1–1,5 s;
  Piper ~5× mais rápido que o tempo real = sem buraco). Cancelamento via `_falaToken`; fallback
  `flutter_tts` por frase se a neural falhar. ⚠️ A voz NÃO fica residente (subprocess por chamada =
  zero RAM parada; modelo de ajuste só em teste, removido depois).
- **V0.1.117 — atalho "Muse Spark" curto:** o App Shortcut ao segurar o ícone perdeu o
  sufixo "(última conversa)" — agora é só "Muse Spark" ("Nova nota" intacto; o destino
  continua abrindo na última conversa).
- **V0.1.116 — até 3 imagens por mensagem:** o clip passa a usar `pickMultiImage` (lista
  `_imagensB64`, máx. 3; chip por imagem com X individual; aviso ao estourar). O app manda
  `imagens_b64` (lista) e o proxy embute as 3 como `image_url` + força o modelo de visão.
  Compat: o proxy ainda aceita o `imagem_b64` único do APK antigo. Servidor reiniciado junto.
- **V0.1.115 — chat não perde mais mensagens ao sair/voltar:** causa era dois
  `salvar` concorrentes (leitura-modificação-gravação): o mais lento sobrescrevia o
  mais novo — ex.: salvar da resposta chegava antes do salvar da pergunta. Fix:
  `ChatStore` com fila FIFO (`_fila`; `salvar`/`remover` encadeiam) + snapshot via
  JSON na hora da chamada (o corte de 120 msgs vale só na cópia, sem mutar a tela).
  Tela passa a esperar (`await`) os saves no envio, troca de modo/modelo/tamanho e
  histórico; o `dispose` (que não pode esperar) vira só reforço. Teste de regressão
  em `chat_test.dart` ("saves concorrentes não perdem mensagens").
- **V0.1.114 — horário + banner modo/tamanho:** (1) **Noção de horário:** o proxy manda
  data+HORA de Brasília + período (`_hoje` → "terça-feira, 13 de outubro de 2026, 08:35 da manhã")
  com ordem explícita de usar para saudações e "ontem à noite/hoje/amanhã" (nunca boa-noite de
  manhã); o app manda `hora` (ms) por mensagem e o proxy prefixa `[dd/MM HH:mm]` no histórico —
  custo de ~15 chars/msg, sem lentidão. Compat: sem `hora` = sem prefixo. (2) **Timestamp na tela:**
  `_rotuloHora()` embaixo da bolha (hoje `HH:mm`, ontem `ontem HH:mm`, senão `dd/MM HH:mm`;
  fora do Copiar). (3) **Banner sempre:** `Modo Calis • Longo` / `Modo Projetos • Curto` /
  `Modo Geral • Curto` (preset+tamanho atuais, atualiza ao trocar); `ChatPreset.coach` encurtou
  o rótulo `Coach Calis`→`Calis`; histórico mostra   `preset · tamanho · data`.
- **V0.1.113 — seletor de TAMANHO da resposta:** novo `enum ChatTamanho {longo, curto}`
  (`chat_models.dart`), guardado POR conversa (como `modelo`/`preset`; JSON compat: ausente =
  `longo`), escolhido no menu **⋮** (divisor abaixo dos modelos, check no ativo). O app manda
  `tamanho` no `/chat`; o proxy, no modo **curto**, acrescenta `_CURTO` ao system — pede ~METADE
  do tamanho, SEM cortar (obriga concluir o raciocínio e terminar as frases) e mantendo o tom
  motivador/propositivo. **`MAX_TOKENS` (12000) NÃO muda:** é só teto — a brevidade vem do
  prompt, então a resposta encolhe mas nunca trunca. Padrão = **longo** (comportamento atual
  preservado). `curto` não vale p/ o preset `resumo` (tem alvo próprio). Teste em `chat_test.dart`.
- **V0.1.112 — abre direto + resposta começa do início:** abrir o chat animava o scroll pela
  conversa toda (250ms do topo ao fim). `_rolarFim` ganhou flags: `instantaneo` (1ms — o pacote
  proíbe duração zero) e `inicioResposta` (`begin` em vez de `end`). Abrir = instantâneo na 1ª
  linha da última resposta (com msg sua por último, mostra o fim); resposta nova = animado até a
  1ª linha dela. Envio (pensando) e busca (meio) inalterados.
- **V0.1.111 — scroll mostra o "pensando":** ao enviar, a tela descia só até a msg enviada e o
  "pensando… Ns" ficava escondido embaixo (parecia travado). Causa: o "pensando" é um item EXTRA
  (`itemCount = n+1`) sem `AutoScrollTag`, e o `_rolarFim` mirava `n-1`. Fix: tag `pensando` no
  índice n + `_rolarFim` mira `n` enquanto `_enviando` (volta a `n-1` ao abrir e ao chegar a resposta).
- **V0.1.109 — persona Muse Spark:** a assistente agora tem nome (**Muse Spark**), gênero
  **feminino** (fala de si no feminino), é **especialista em neurociência e escritora** e tem tom
  **amigável/elogioso/motivador com crítica honesta** (elogio + contraponto, fecha positivo e na
  maioria das vezes com pergunta propositiva). Servidor: bloco `_PERSONA` em `app.py` via `_IDENT`
  (vale nos 3 modos; `INSTRUCOES.md` documenta que personalidade mora no código). App: textos
  visíveis ("Muse (assistente)", atalho, hints) viraram "Muse Spark" no feminino. Voz neural já era
  feminina (FranciscaNeural/Piper faber) — combina.
- **V0.1.108 — voz neural pt-BR:** o botão de áudio tenta primeiro a **voz neural feminina
  pt-BR** (`pt-BR-FranciscaNeural`, Microsoft Edge, sem chave e sem custo) via novo endpoint
  do proxy **  `POST /taskix/tts`** (`app.py`, teto 3000 chars/pedido; `requirements.txt` ganhou
  `edge-tts` + `gTTS`). Cascata no servidor: **Piper local primeiro** (neural pt-BR
  `pt_BR-faber-medium`, offline em `/opt/taskix-chat/vozes/`, ~2–3 s p/ frase curta —
  sempre a mesma voz, sem depender de IP); Edge depois; Tradutor em pedaços de ~90 chars;
  se tudo falhar, 502 e o app usa o TTS local sem erro visível. (Edge dá 403 no IP da VPS
  desde 2026-10-12; Kokoro-82M foi avaliado e descartado: 15 s p/ 6 s de áudio em 1 vCPU.) App: `ChatService.audioNeural` busca o MP3 e toca com `audioplayers`
  (ampulheta ⌛ enquanto gera, ~2–5 s); qualquer falha cai em silêncio para o TTS local
   (`flutter_tts`, que continua como fallback). Caddy não mudou (`/taskix/*` já cobre a rota).
- **V0.1.106:** **Busca dentro da conversa** (lupa na AppBar): grifa as ocorrências e pula até
  elas (`scroll_to_index` + `AutoScrollTag`; ▲/▼ e contador i/N). (Servidor) `MAX_TOKENS=8000`
  (respostas longas, ex.: resumir 10 livros, não cortam mais). Contexto de entrada é grande:
  testado o modelo lendo ~100k chars e achando uma palavra no fim — arquivos de conhecimento
  (KB) são triviais.
- **V0.1.105:** App Shortcut (segurar o ícone) ganhou **"Muse (última conversa)"** além de "Nova
  nota" (`QuickActions` em `projetos_screen.dart`, gated por `ChatConfig.habilitado`). Conhecimento
  do Muse ampliado em `conhecimento/contexto_ia.md` (famílias de modelos Claude/GPT/Gemini +
  sistemas agênticos, curado/datado).
- **V0.1.104 — contexto IA no Projetos:** `contexto_ia.md` também injetado no modo **Projetos**.
  Endpoint do gateway = **OpenCode Zen Go** (`opencode.ai/zen/go/...`); DeepSeek flash = faixa
  barata/grátis (por isso o usage mostra ~0).
  ⚠️ **YouTube REMOVIDO na V0.1.108** (app + proxy `/youtube` + `youtube.py` + cookies + yt-dlp/
  deno): o YouTube bloqueia o IP da VPS ("Sign in to confirm you're not a bot") mesmo com cookies
  válidos — só funcionaria com proxy residencial. **Não reintroduzir** sem um proxy. Fluxo do
  usuário agora: ele cola no Muse o resumo que o Gemini faz do vídeo e debate.
- **V0.1.103 — imagem (visão) + voz + contexto IA:** clip → **Anexar imagem** (`image_picker`,
  base64); o app manda `imagem_b64`, o proxy embute na última msg (formato vision OpenAI-compat)
  e **força o modelo com visão** (`deepseek-v4-flash-vision-exp`). **TTS escolhe voz FEMININA
  pt-BR já instalada** (não baixa; pitch 1.08). Novo arquivo de conhecimento
  `conhecimento/contexto_ia.md` (mundo da IA 2024→hoje, curado/editado — a IA NÃO navega na web)
  injetado no modo **Geral** (junto do `pessoal.md`).
- **V0.1.102 — modelo + TTS + resumo:** ⚠️ **`muse-spark` saiu do ar** (gateway devolve 400
  `ModelProtocolUnsupported`); o Muse agora usa **DeepSeek**. Seletor de **modelo** por conversa
  (menu ⋮): **Rápido** = `deepseek-v4-flash-vision-exp` (padrão, com visão) · **Caprichado** =
  `deepseek-v4.1-flash` (+ elaborado, + lento). `.env`: `OPENCODE_GO_MODEL`/`OPENCODE_FALLBACK`/
  `MAX_TOKENS=3500`; proxy aceita `model` (allowlist `MODELOS_OK`). Trocar de modelo no meio da
  conversa funciona (o histórico é reenviado, o novo modelo lê tudo). **Botão de ÁUDIO** (TTS
  `flutter_tts`, pt-BR) no canto da bolha da IA. **Resumo da conversa** (menu ⋮ → preset `resumo`
  no proxy) p/ colar em outra IA. Banner do Coach encurtado p/ "Modo Coach Calis Timer".
- **V0.1.101:** conhecimento do Muse reorganizado na VPS em `/opt/taskix-chat/conhecimento/`
  (`projetos.md` → modo Projetos; `pessoal.md` → modo Geral; `INSTRUCOES.md` = guia p/ outra IA/
  usuário editar via Termius, com DATAS `[AAAA-MM-DD]`). O proxy injeta a **data de hoje** (pt-BR).
  **Pendente (usuário aprovou incluir tudo):** `conhecimento/treino-principios.md` p/ o modo Coach
  (doutrina: julgar por 6–10 sem, dose mínima, reavaliação sono→nutri→hormônios→variáveis,
  parar a RIR 2–3, frequência distribuída, pliometria SÓ com trava de articulação — joelho do
  usuário em observação —, imaginação mental só como curiosidade). Proxy deve injetar no Coach
  com a regra "prefira ao achismo" + nunca debater dia/data (ver âncora `hoje` V0.1.186).
  App: **anexo (clip)** no campo de texto (colar texto ou arquivo via `file_picker`; vai junto da
  mensagem); lista **invertida** (`reverse:true`) — sempre abre na mensagem mais recente; **renomear
  reflete no título na hora**.
- **V0.1.100:** o Muse **reabre a ÚLTIMA conversa** usada (`ChatStore.marcarUltima/ultimaId`,
  chave `taskix_muse_ultima_v1`; salva no `dispose`). O **título do topo = nome da conversa**
  (fonte 14, até 2 linhas). **Segurar uma conversa no histórico = renomear.** Atalho do **Muse
  dentro do projeto**: botão à esquerda do "ver como pastas" em `projeto_screen.dart` (gated por
  `ChatConfig.habilitado`).
