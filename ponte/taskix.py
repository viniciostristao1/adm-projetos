#!/usr/bin/env python3
"""Ponte do Taskix, lado do chat. O pedido fica numa caixa e vale quando o dono puxa a tela
de Projetos para baixo. Hora no fuso de Brasília. PROJETO e ABA pelo nome (um trecho basta).

  taskix.py ver                      projetos, abas e lembretes da última puxada (sem o texto das notas)
  taskix.py nota PROJETO TEXTO [aba=ABA] [novo=sim]     TEXTO "-" lê da entrada padrão
  taskix.py projeto NOME             cria um projeto vazio
  taskix.py lembrete AAAA-MM-DD HH:MM TEXTO [repete=diario|semanal]
  taskix.py cancelar ID              cancela um lembrete (ID do "ver")
  taskix.py desfazer PEDIDO          tira a caixinha que um pedido criou (se ele não mexeu nela)
  taskix.py fila | resultados        o que espera o app | o que o app respondeu
  taskix.py retirar PEDIDO           tira da fila um pedido que o app ainda não buscou
  taskix.py codigo                   código de conexão: SEGREDO, só se o dono pedir"""
import fcntl, json, os, re, shutil, sys, time, unicodedata, uuid
from datetime import datetime
from zoneinfo import ZoneInfo

E = os.environ.get('PONTE_ESTADO', '/var/lib/taskix-ponte/estado.json')
X = os.environ.get('PONTE_EXTRATO', '/var/lib/taskix-ponte/extrato.json')
BRT = ZoneInfo('America/Sao_Paulo')
# Versão do app (o N de V0.1.N) que entende cada pedido. App antigo responderia "comando
# desconhecido" e o pedido se perderia: por isso ele nem entra na fila.
MINIMA = {'nota_add': 239, 'proj_add': 239, 'nota_desfazer': 239, 'lemb_add': 239, 'lemb_cancelar': 239}


def caixa(fn):
    with open(E + '.lock', 'a') as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        try: est = json.load(open(E))
        except FileNotFoundError: est = {}
        est.setdefault('cmds', []); est.setdefault('resultados', [])
        r = fn(est)
        json.dump(est, open(E + '.tmp', 'w'), ensure_ascii=False)
        os.replace(E + '.tmp', E); os.chmod(E, 0o640)
        try: shutil.chown(E, 'taskixponte', 'taskixponte')
        except (LookupError, PermissionError): pass
        return r


def foto():
    try: return json.load(open(X))
    except FileNotFoundError: sys.exit('o app ainda não se ligou: o dono precisa colar o código em Configurações → Chat do Claude e puxar a tela para baixo')


def norm(s):
    s = unicodedata.normalize('NFD', s.lower())
    return ' '.join(''.join(c for c in s if not unicodedata.combining(c)).split())


def achar(nomes, q, oque):
    """Mesma regra do app: nome igual; senão, o único que contém o trecho."""
    iguais = [n for n in nomes if norm(n) == norm(q)] or [n for n in nomes if norm(q) in norm(n)]
    if len(iguais) > 1: sys.exit(f'mais de um(a) {oque} com "{q}": {", ".join(iguais)}')
    return iguais[0] if iguais else None


def por(op, **campos):
    v = foto().get('versao', 0)
    if v < MINIMA[op]: sys.exit(f'o app dele é a V0.1.{v}; este pedido exige a V0.1.{MINIMA[op]}. Nada entrou na fila')
    cmd = {'id': uuid.uuid4().hex[:12], 'op': op, 'criado': time.time(), **campos}
    def f(e):
        if len(e['cmds']) >= 200: sys.exit('caixa cheia')
        e['cmds'].append(cmd)
    caixa(f)
    print('na fila:', cmd['id'], json.dumps(campos, ensure_ascii=False)[:300])


def separar(args, permitidos):
    livres, op = [], {}
    for a in args:
        m = re.fullmatch(r'([a-z]+)=(.*)', a, re.S)
        if m and m[1] in permitidos: op[m[1]] = m[2]
        else: livres.append(a)
    return livres, op


def ver():
    f = foto()
    print(f'App V0.1.{f["versao"]}, visto em {datetime.fromtimestamp(f["atualizado"], BRT):%d/%m/%Y %H:%M} (Brasília)\n\nPROJETOS')
    for p in f['projetos']:
        marcas = (' [em andamento]' if p['andamento'] else '') + (' [com senha]' if p['trancado'] else '')
        print(f'- {p["nome"]}{marcas}: ' + ', '.join(f'{a["nome"]} ({a["caixinhas"]})' for a in p['abas']))
    print('\nLEMBRETES')
    for l in f['lembretes'] or []:
        print(f'- {l["id"]}: {l["quando"]} {l["texto"]}' + ('' if l['repete'] == 'none' else f' (repete: {l["repete"]})'))


def main(a):
    if not a: sys.exit(__doc__)
    op, r = a[0], a[1:]
    if op == 'ver' and not r: return ver()
    if op == 'nota':
        livres, o = separar(r, {'aba', 'novo'})
        if len(livres) != 2: sys.exit('uso: nota PROJETO TEXTO [aba=ABA] [novo=sim]  (texto entre aspas)')
        projeto, texto = livres
        texto = (sys.stdin.read() if texto == '-' else texto).strip()
        if not texto: sys.exit('nota sem texto')
        if len(texto) > 20000: sys.exit('nota grande demais (20 mil letras)')
        ps = {p['nome']: p for p in foto()['projetos']}
        nome = achar(list(ps), projeto, 'projeto')
        novo = o.get('novo') == 'sim'
        if not nome and not novo: sys.exit(f'projeto "{projeto}" não existe. Há: {", ".join(ps)}. Para criar: novo=sim')
        if nome and o.get('aba'):
            abas = [x['nome'] for x in ps[nome]['abas']]
            o['aba'] = achar(abas, o['aba'], 'aba') or sys.exit(f'"{nome}" só tem as abas: {", ".join(abas)}')
        return por('nota_add', projeto=nome or projeto, texto=texto, **({'aba': o['aba']} if o.get('aba') else {}), **({'novo': True} if not nome else {}))
    if op == 'projeto' and len(r) == 1 and r[0].strip():
        if any(norm(p['nome']) == norm(r[0]) for p in foto()['projetos']): sys.exit('já existe um projeto com esse nome')
        return por('proj_add', nome=r[0].strip())
    if op == 'lembrete':
        livres, o = separar(r, {'repete'})
        if len(livres) != 3: sys.exit('uso: lembrete AAAA-MM-DD HH:MM TEXTO [repete=diario|semanal]')
        try: q = datetime.strptime(f'{livres[0]} {livres[1]}', '%Y-%m-%d %H:%M')
        except ValueError: sys.exit('data ou hora inválida (AAAA-MM-DD HH:MM)')
        if q <= datetime.now(BRT).replace(tzinfo=None): sys.exit(f'esse horário já passou (agora: {datetime.now(BRT):%d/%m %H:%M} em Brasília)')
        if o.get('repete', 'diario') not in ('diario', 'semanal'): sys.exit('repete: diario ou semanal')
        if not 0 < len(livres[2].strip()) <= 200: sys.exit('texto do lembrete: de 1 a 200 letras')
        return por('lemb_add', texto=livres[2].strip(), quando=f'{q:%Y-%m-%d %H:%M}', repete=o.get('repete', 'none'))
    if op == 'cancelar' and len(r) == 1:
        if not any(str(l['id']) == r[0] for l in foto()['lembretes']): sys.exit('não há lembrete com esse ID na última puxada')
        return por('lemb_cancelar', alvo=r[0])
    if op == 'desfazer' and len(r) == 1:
        if any(c['id'] == r[0] for c in caixa(lambda e: e['cmds'])): sys.exit('o app ainda não buscou esse pedido: use retirar')
        return por('nota_desfazer', alvo=r[0])
    if op == 'retirar' and len(r) == 1:
        def f(e):
            n = len(e['cmds']); e['cmds'] = [c for c in e['cmds'] if c['id'] != r[0]]
            return n - len(e['cmds'])
        return print('retirado da fila' if caixa(f) else 'não está na fila')
    if op in ('fila', 'resultados') and not r:
        return print(json.dumps(caixa(lambda e: e['cmds' if op == 'fila' else 'resultados'][-20:]), ensure_ascii=False, indent=1))
    if op == 'codigo' and not r:
        env = dict(l.strip().split('=', 1) for l in open('/opt/taskix-ponte/.env') if '=' in l)
        return print(f"{env['PONTE_URL']}|{env['PONTE_TOKEN']}")
    sys.exit(__doc__)


if __name__ == '__main__':
    main(sys.argv[1:])
