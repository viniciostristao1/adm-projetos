"""Caixa de comandos do Taskix (ponte chat -> app). Só stdlib.
O app consulta (GET /pendentes), confirma (POST /feito) e envia a foto dos dados (POST /extrato).
Quem coloca comandos na caixa é o CLI local (taskix.py), nunca a internet.
Limites: <=200 comandos, <=100 resultados, corpo <=64 KB, extrato <=2 MB (nada cresce sem fim).
Configuração só por ambiente: PONTE_TOKEN (chave), PONTE_ESTADO, PONTE_EXTRATO, PONTE_PORTA."""
import fcntl, hmac, json, os, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ESTADO = os.environ.get('PONTE_ESTADO', '/var/lib/taskix-ponte/estado.json')
EXTRATO = os.environ.get('PONTE_EXTRATO', '/var/lib/taskix-ponte/extrato.json')
TOKEN = os.environ.get('PONTE_TOKEN', '')
MAX_CMDS, MAX_RES, MAX_BODY, MAX_EXTRATO = 200, 100, 64 * 1024, 2 * 1024 * 1024
TTL = 30 * 86400


def com_trava(fn):
    with open(ESTADO + '.lock', 'a') as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        try:
            try:
                est = json.load(open(ESTADO))
            except Exception:
                est = {}
            est.setdefault('cmds', []); est.setdefault('resultados', [])
            agora = time.time()
            est['cmds'] = [c for c in est['cmds'] if agora - c.get('criado', agora) < TTL][-MAX_CMDS:]
            r = fn(est)
            tmp = ESTADO + '.tmp'
            json.dump(est, open(tmp, 'w'), ensure_ascii=False)
            os.replace(tmp, ESTADO)
            return r
        finally:
            fcntl.flock(lk, fcntl.LOCK_UN)


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _json(self, code, obj):
        b = json.dumps(obj, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header('Content-Type', 'application/json; charset=utf-8')
        self.send_header('Content-Length', str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def _ler_corpo(self, limite):
        """Content-Length OU chunked (o HttpClient do Dart manda chunked)."""
        if 'chunked' in self.headers.get('Transfer-Encoding', '').lower():
            out = b''
            while True:
                n = int(self.rfile.readline().split(b';')[0].strip() or b'0', 16)
                if n == 0:
                    self.rfile.readline()
                    return out
                if len(out) + n > limite:
                    raise ValueError
                out += self.rfile.read(n)
                self.rfile.readline()
        n = int(self.headers.get('Content-Length', '0') or 0)
        if n > limite:
            raise ValueError
        return self.rfile.read(n)

    def _auth(self):
        return bool(TOKEN) and hmac.compare_digest(self.headers.get('Authorization', ''), 'Bearer ' + TOKEN)

    def do_GET(self):
        if self.path == '/saude':
            return self._json(200, {'ok': True})
        if not self._auth():
            return self._json(401, {'erro': 'sem permissão'})
        if self.path == '/pendentes':
            return self._json(200, {'cmds': com_trava(lambda e: list(e['cmds']))})
        self._json(404, {'erro': 'não existe'})

    def do_POST(self):
        if not self._auth():
            return self._json(401, {'erro': 'sem permissão'})
        if self.path == '/extrato':  # foto para consulta: nomes, contagens e lembretes (sem o texto das notas)
            try:
                corpo = json.loads(self._ler_corpo(MAX_EXTRATO) or b'{}')
                assert isinstance(corpo.get('projetos'), list) and isinstance(corpo.get('lembretes'), list)
            except ValueError:
                return self._json(413, {'erro': 'grande demais'})
            except Exception:
                return self._json(400, {'erro': 'json inválido'})
            corpo['atualizado'] = time.time()
            tmp = EXTRATO + '.tmp'
            json.dump(corpo, open(tmp, 'w'), ensure_ascii=False)
            os.replace(tmp, EXTRATO)
            return self._json(200, {'ok': True})
        if self.path != '/feito':
            return self._json(404, {'erro': 'não existe'})
        try:
            corpo = json.loads(self._ler_corpo(MAX_BODY) or b'{}')
        except ValueError:
            return self._json(413, {'erro': 'grande demais'})
        except Exception:
            return self._json(400, {'erro': 'json inválido'})
        res = [r for r in corpo.get('resultados', []) if isinstance(r, dict) and 'id' in r][:MAX_CMDS]

        def f(e):
            ids = {str(r['id']) for r in res}
            e['cmds'] = [c for c in e['cmds'] if str(c['id']) not in ids]
            for r in res:
                e['resultados'].append({'id': str(r['id']), 'ok': bool(r.get('ok')),
                                        'msg': str(r.get('msg', ''))[:300], 'quando': time.time()})
            e['resultados'] = e['resultados'][-MAX_RES:]
        com_trava(f)
        self._json(200, {'ok': True})


if __name__ == '__main__':
    ThreadingHTTPServer(('127.0.0.1', int(os.environ.get('PONTE_PORTA', '8097'))), H).serve_forever()
