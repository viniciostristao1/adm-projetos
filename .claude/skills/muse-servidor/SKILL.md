---
name: muse-servidor
description: Muda a Muse (chat do Taskix) no servidor /opt/taskix-chat: pronúncia (nos dois dicionários, servidor e app), conhecimento, prompt, modos ou modelo, com backup, reinício e teste de /health. Usar quando o dono pedir uma dessas mudanças. Só com o "pode executar" do dono, a cada vez. Não usar para publicar o APK (publicar-taskix) nem para trocar a chave do gateway.
---

# Muse no servidor — Taskix

> **Muse aposentada:** servidor desligado em 26/12/2026 e fora do app desde a V0.1.239. Este roteiro só serve se o dono a quiser de volta (`MUSE.md`).

Fonte da verdade: `MUSE.md` (§1 arquitetura, §4 pronúncia, §7 conhecimento, §8 modos/modelo, §9 checklist) e `AGENTS.md` §6. **`/opt/taskix-chat` fica FORA da pasta do projeto e é produção** (a Muse fala com o usuário todo dia): esta skill é um roteiro com travas, não licença para editar à vontade. Se divergir do `MUSE.md`, vale o `MUSE.md` (e conserte esta skill).

## Portão
- **Só com o "pode executar" explícito do usuário, a cada vez**, dizendo o que vai mudar (palavra/linha/modo/modelo). Sem isso: só ler e propor.
- **NUNCA** mostrar, copiar, registrar ou colocar em commit o `.env`, a chave do gateway (`oc_sk_…`), os `*-sa.json` (contas de serviço) ou IPs. Trocar a chave = só o dono (`setkey.sh`), nunca esta skill. A chave do gateway é a mesma do Cread: trocar uma derruba as duas.
- **Mudança só em `conhecimento/*.md` NÃO precisa reiniciar** (a Muse lê a cada mensagem). Mudança em `app.py` (pronúncia, prompt, modos, modelo) **precisa** `systemctl restart taskix-chat`.
- Nada de segredo, chave, IP ou estratégia de trading dentro de `conhecimento/` (o texto vai a um gateway externo).
- VPS compartilhada com o trader: um comando por vez, sem rodar modelos pesados; não reiniciar outros serviços.

## 1. Pronúncia de uma palavra (DOIS lados)
1. Reescrever a palavra **como ela deve SOAR**, com acento na sílaba tônica (ex.: `bike`→`báik`, `halter`→`altér`); só afeta a fala, não a escrita na tela. Combinar com o usuário e testar de ouvido (é iterativo).
2. **Servidor:** cópia `cp /opt/taskix-chat/app.py /opt/taskix-chat/app.py.bak.$(date +%Y%m%d-%H%M%S)`; acrescentar a entrada em `PRONUNCIA_FALA` (dicionário em `app.py`); `python3 -c "import ast;ast.parse(open('/opt/taskix-chat/app.py').read())"`; `systemctl restart taskix-chat`; `systemctl is-active taskix-chat` e `curl -s localhost:8092/health` (esperado `"ok":true`).
3. **App:** a MESMA entrada no `const mapa` de `_normalizarFala` em `lib/chat/chat_screen.dart` (dentro deste repositório) → vira versão pela skill `publicar-taskix` (a voz on-device só muda depois do APK novo).
4. Manter os dois **em sincronia**; registrar a palavra na entrada da versão, no `CHANGELOG.md`, e, se fizer sentido, em `MUSE.md` §4.

## 2. Conhecimento (o que a Muse "sabe")
1. Escolher o arquivo certo em `/opt/taskix-chat/conhecimento/`: `perfil.md` (comida/equipamento), `pessoal.md` (rotina/pessoal), `projetos.md` (estado dos apps, curado, sem segredos), `calis_*.md`, `livros.md`, `cread.md`.
2. Cópia de segurança do arquivo (`cp x.md x.md.bak.AAAAMMDD`), depois **acrescentar uma linha com data** `[AAAA-MM-DD] …` — **nunca apagar o histórico**.
3. Sem reinício. Testar com uma pergunta coberta pela mudança (pelo app, com o usuário).
4. Não há espelho para atualizar: o do Claude chat foi aposentado em 2026-12-09 (`MUSE.md` §7). O assistente pessoal do dono no Claude Code tem contexto próprio e separado: não copie nada para lá.

## 3. Prompt, modos ou modelo
- Persona/modos/`_ACAO`/`MODELOS_OK` ficam em `app.py` (e `ChatPreset`/`ChatModelo` em `lib/chat/chat_models.dart` no app). Cópia → editar → `ast.parse` → reiniciar → `/health` → pergunta de teste.
- Modelo padrão e reserva ficam no `.env` do servidor (`OPENCODE_GO_MODEL`, `OPENCODE_FALLBACK`): **só o dono edita o `.env`** (a skill nunca o lê nem o mostra). O catálogo do gateway muda — modelo novo exige teste real; modelo morto devolve `410`/`400`.

## Conferência
`systemctl is-active taskix-chat` = `active`; `curl -s localhost:8092/health` = `ok`; `ls -t /opt/taskix-chat/*.bak.*` mostra a cópia feita agora; `git status` do projeto sem segredo.

## Entrega
Dizer: o que mudou (palavra/linha/modo), em quais arquivos, o nome da cópia de segurança e **o comando para desfazer** (`cp` da cópia de volta + `systemctl restart taskix-chat`), e se falta publicar o app (pronúncia). Nunca colar conteúdo de `.env` ou chave.

## Nunca
- Editar só um lado da pronúncia; reiniciar o serviço sem cópia nem teste de `/health`; apagar linhas de `conhecimento/`.
- Ler/mostrar `.env`, chaves, `*-sa.json`; colocar segredo/IP/trading em `conhecimento/`; tocar em outros serviços da VPS.
