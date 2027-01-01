#!/usr/bin/env python3
"""Testa o servidor e a ferramenta numa pasta temporária (porta 18097), com dados fictícios.
Não toca na caixa de verdade. Uso: python3 ponte/testar.py"""
import json, os, subprocess, sys, tempfile, time, urllib.error, urllib.request
AQUI = os.path.dirname(os.path.abspath(__file__))
n = 0


def ok(cond, oque):
    global n
    n += 1
    if not cond: sys.exit(f'FALHOU: {oque}')


with tempfile.TemporaryDirectory() as d:
    env = {**os.environ, 'PONTE_ESTADO': d + '/e.json', 'PONTE_EXTRATO': d + '/x.json', 'PONTE_TOKEN': 'chave-de-teste', 'PONTE_PORTA': '18097'}

    def cli(*a, entrada=None):
        r = subprocess.run([sys.executable, '-B', AQUI + '/taskix.py', *a], env=env, capture_output=True, text=True, input=entrada)
        return r.returncode, r.stdout + r.stderr

    def http(rota, corpo=None, chave='chave-de-teste'):
        req = urllib.request.Request('http://127.0.0.1:18097' + rota, None if corpo is None else json.dumps(corpo).encode(), {'Authorization': 'Bearer ' + chave})
        try:
            with urllib.request.urlopen(req, timeout=5) as r: return r.status, json.load(r)
        except urllib.error.HTTPError as e: return e.code, None

    srv = subprocess.Popen([sys.executable, '-B', AQUI + '/servidor.py'], env=env)
    try:
        for _ in range(50):
            try: http('/saude'); break
            except OSError: time.sleep(.1)
        ok(http('/pendentes', chave='errada')[0] == 401, 'chave errada é recusada')
        ok(http('/extrato', {'x': 1})[0] == 400, 'foto fora do formato é recusada')
        ok('ainda não se ligou' in cli('nota', 'Casa', 'x')[1], 'sem foto, nada entra na fila')
        foto = {'versao': 239, 'projetos': [{'nome': 'Reforma da casa', 'andamento': True, 'trancado': False, 'abas': [{'nome': 'Tarefas', 'caixinhas': 2}, {'nome': 'Ideias', 'caixinhas': 0}]}, {'nome': 'Viagem', 'andamento': False, 'trancado': True, 'abas': [{'nome': 'Tarefas', 'caixinhas': 1}]}, {'nome': 'Viagem longa', 'andamento': False, 'trancado': False, 'abas': []}],
                'lembretes': [{'id': 7, 'texto': 'pagar a luz', 'quando': '2030-01-01 08:00', 'repete': 'none'}]}
        ok(http('/extrato', {**foto, 'versao': 238})[0] == 200, 'aceita a foto')
        ok('exige a V0.1.239' in cli('nota', 'Reforma', 'x')[1] and http('/pendentes')[1]['cmds'] == [], 'app antigo não perde pedido')
        http('/extrato', foto)
        ok('Viagem: ' in cli('ver')[1].replace(' [com senha]', '') and '7: 2030-01-01' in cli('ver')[1], 'ver')
        ok(cli('nota', 'reforma', 'comprar a=b', 'aba=ideias')[0] == 0, 'nota com aba e com "=" no texto')
        ok(cli('nota', 'viagem', '-', entrada='linha 1\nlinha 2\n')[0] == 0, 'nota da entrada padrão')
        for ruim in (('nota', 'viag', 'x'), ('nota', 'Horta', 'x'), ('nota', 'Reforma', 'x', 'aba=zzz'), ('nota', 'Reforma', ' '), ('lembrete', '2020-01-01', '08:00', 'x'),
                     ('lembrete', '2030-02-30', '08:00', 'x'), ('lembrete', '2030-01-02', '08:00', 'x', 'repete=mensal'), ('cancelar', '99'), ('projeto', 'VIAGEM'), ('abc',)):
            ok(cli(*ruim)[0] != 0, f'recusa {ruim}')
        ok(cli('nota', 'Horta', 'x', 'novo=sim')[0] == 0, 'projeto novo')
        ok(cli('lembrete', '2030-01-02', '08:00', 'pagar', 'repete=semanal')[0] == 0, 'lembrete')
        ok(cli('cancelar', '7')[0] == 0, 'cancelar')
        cmds = http('/pendentes')[1]['cmds']
        ok([c['op'] for c in cmds] == ['nota_add', 'nota_add', 'nota_add', 'lemb_add', 'lemb_cancelar'], 'ordem da fila')
        ok(cmds[0]['aba'] == 'Ideias' and cmds[1]['projeto'] == 'Viagem' and cmds[1]['texto'] == 'linha 1\nlinha 2' and 'novo' not in cmds[1] and cmds[2]['novo'] is True, 'conteúdo dos pedidos')
        ok('use retirar' in cli('desfazer', cmds[0]['id'])[1], 'desfazer antes da hora')
        cli('retirar', cmds[4]['id'])
        ok(http('/feito', {'resultados': [{'id': c['id'], 'ok': True, 'msg': 'ok'} for c in cmds[:3]]})[0] == 200, 'feito')
        ok([c['id'] for c in http('/pendentes')[1]['cmds']] == [cmds[3]['id']], 'só sai da fila o que foi feito')
        ok(cmds[0]['id'] in cli('resultados')[1] and cli('desfazer', cmds[0]['id'])[0] == 0, 'resultados e desfazer')
    finally:
        srv.terminate(); srv.wait()
print(f'ponte do Taskix: {n} conferências ok')
