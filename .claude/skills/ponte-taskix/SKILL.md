---
name: ponte-taskix
description: Anota num projeto do Taskix, cria projeto e marca, cancela ou consulta lembretes do app pelo chat, usando a ponte com a VPS. Usar quando o dono disser "anota no Taskix", "anota no projeto X", "me lembra amanhã às 9 de...", "cancela o lembrete de..." ou perguntar que projetos ou lembretes tem no Taskix. Não usar para ler, corrigir ou apagar o que ele escreveu nas notas (o chat não tem acesso), para vencimentos do carro (ponte-carlog) nem para mudar o código da ponte.
---

# Ponte do Taskix: pedidos do dono

Fonte da verdade: `/root/adm-projetos/ponte/LEIA-ME.md`. Uso completo: `/opt/taskix-ponte/taskix.py` sem argumentos.

1. `cd /opt/taskix-ponte && ./taskix.py ver`: projetos, abas e lembretes da **última puxada** (dizer a data, se ele perguntar por eles).
2. Um comando por pedido:
   - `./taskix.py nota "Projeto" "texto" [aba=Ideias]`. Texto com várias linhas: `nota "Projeto" -` e o texto pela entrada padrão. Sem projeto dito: perguntar qual, com os nomes do `ver`. Projeto que não existe: confirmar com ele antes de `novo=sim`.
   - `./taskix.py lembrete 2027-01-15 09:00 "texto" [repete=diario|semanal]`, no horário de Brasília. Sem hora dita: perguntar.
   - `./taskix.py cancelar ID` (ID do `ver`), `./taskix.py desfazer PEDIDO` (só a caixinha que o chat criou).
3. Pedir para ele **puxar a tela de Projetos para baixo**. O lembrete só passa a existir depois disso: se for para daqui a pouco, dizer para puxar já.
4. `./taskix.py resultados` e só então dizer que foi feito.

Anotar com as palavras dele, sem resumir nem enfeitar. Pedido na fila é real: não usar a caixa dele para teste. O `codigo` é segredo: mostrar só se ele pedir para ligar o app.
"O app ainda não se ligou" = falta colar o código em Configurações → Chat do Claude e puxar a tela uma vez.
