# PROTOCOLO_VPS.md — como rodar verificação sem derrubar a VPS

A VPS tem **3,8 GB de RAM** (conferido com `free -h`) e roda o trader, outros apps e as sessões de IA juntos. Em 2026-11-25 um
`flutter analyze` com várias sessões abertas provavelmente esgotou a memória e o `systemd-oomd` matou todos os tmux (sessões perdidas)
— causa provável, não confirmada. Este protocolo existe para isso não se repetir. Vale para qualquer IA.
Referências: [`AGENTS.md`](AGENTS.md) §1 (restrições da VPS), §3 e §4. Incidente anterior (2026-10-12): swap a 100% e pressão alta depois de `flutter test` + venv de teste — por isso `pip install` de teste só em venv descartável em `/tmp`.

## 1. Antes de qualquer coisa pesada
```bash
free -h                                                        # confirmar ~2 GB livres (estimativa)
ps aux | grep -Ei "dart|flutter|java|gradle" | grep -v grep   # nada rodando de sessão anterior
```
Só encerre processo **órfão do próprio projeto** (`kill <pid>`), um por vez, e relate o que foi encerrado. Nunca `killall`, nunca mexa em
processo alheio (trader, outros apps, outras sessões).

## 2. Regras de execução (sempre)
- **Um comando por vez, sem paralelismo e sem sub-agentes** — nunca dois `flutter` juntos. Rodar como root avisa, mas funciona.
- Testes sempre com **`-j 1`**: `flutter test -j 1`. Teste avulso: `flutter test test/<arquivo>_test.dart -j 1`.
- Verificação (na raiz do repositório): `flutter analyze` e `flutter test -j 1`. Em sessão longa, em segundo plano com log:
  ```bash
  cd /root/adm-projetos
  nohup bash -c '/root/flutter/bin/flutter analyze; /root/flutter/bin/flutter test -j 1' > /tmp/taskix-verifica.log 2>&1 &   # em SEQUÊNCIA, nunca os dois juntos
  ```
  Acompanhe por `tail`; se a sessão cair, o processo costuma sobreviver — mas o `systemd-oomd` pode matar o processo junto.
- **NUNCA `flutter build apk`/`appbundle` local** (memória/tempo) — APK e AAB saem **só pelo CI** (`AGENTS.md` §1 e §4).
- Se qualquer passo falhar por memória (OOM, `dart` morto): **pare tudo e relate antes de tentar de novo**.
- Depois de cada comando pesado, confira com o `ps` do §1 que nada ficou rodando. Em alerta de memória: `free -m` e os maiores consumidores (`ps aux --sort=-rss | head`), e relate antes de encerrar qualquer coisa (regra do §1).

## 3. No fim da sessão
Nada de `flutter`/`dart` rodando, `git status` sem alterações suas pendentes, nenhum segredo no diff.
