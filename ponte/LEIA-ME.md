# Ponte do Taskix (chat → app)

O dono pede no chat ("anota no projeto X…", "me lembra amanhã às 9"); o pedido fica numa caixa na VPS; quando ele **puxa a tela de Projetos para baixo**, o app busca, aplica e confirma. Nada roda sozinho.

| Arquivo | Papel |
|---|---|
| `servidor.py` | a caixa (só stdlib): `/pendentes`, `/feito`, `/extrato`, `/saude` |
| `taskix.py` | ferramenta do chat; o uso está no topo do arquivo |
| `testar.py` | testa os dois numa pasta temporária, com dados fictícios |
| `taskix-ponte.service` | serviço systemd |
| `../lib/ponte.dart` | lado do app (regras no AGENTS §8.6) |

**Privacidade:** a VPS guarda os pedidos (com o texto que o dono ditou no chat), os últimos resultados e uma foto com nomes de projetos e abas, contagens e lembretes. O texto das notas dele não sai do celular.

**Instalado em** `/opt/taskix-ponte` (usuário `taskixponte`, porta 8097, dados em `/var/lib/taskix-ponte`, rota `/tkx/*` no Caddy). Endereço e chave ficam no `.env` de lá (`PONTE_URL`, `PONTE_TOKEN`), nunca aqui: o repositório é público.

**Mudou `servidor.py` ou `taskix.py`?** `python3 ponte/testar.py`, copiar para `/opt/taskix-ponte/` e, se foi o servidor, `systemctl restart taskix-ponte`.

**Desligar:** `systemctl disable --now taskix-ponte`; no app, Configurações → Chat do Claude → Desligar.
