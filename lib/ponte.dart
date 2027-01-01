/// Ponte chat → Taskix: o Claude deixa pedidos numa caixa na VPS; o app os busca
/// SÓ quando o dono puxa a tela de Projetos para baixo (nada roda sozinho), aplica
/// e confirma. Manual: `ponte/LEIA-ME.md`.
///
/// O que pode: criar caixinha, criar projeto, criar e cancelar lembrete, e desfazer
/// uma caixinha que a própria ponte criou. NUNCA altera nem apaga o que o dono
/// escreveu (REGRA DE OURO, AGENTS §1), e o TEXTO das notas dele não sai do
/// aparelho: o chat recebe só nomes de projetos e abas, contagens e lembretes.
///
/// O endereço e a chave não estão no código (repo público): o dono cola o "código
/// de conexão" `https://…|chave` nas Configurações; fica só no aparelho.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lembretes.dart';
import 'models.dart';
import 'storage.dart';
import 'versao.dart';

const _chaveCodigo = 'ponte_codigo_v1';
const _chaveAplicados = 'ponte_aplicados_v1';
const _maxAplicados = 300;
const int maxTextoNota = 20000;
const int maxTextoLembrete = 200;

typedef Resultado = ({bool ok, String msg});

/// Muda de valor quando a ponte altera as notas: telas de projeto já montadas (a
/// aba Estudos fica viva por baixo) se redesenham.
final ValueNotifier<int> ponteMudouNotas = ValueNotifier<int>(0);

// ───────────────────────────── regras (puras) ─────────────────────────────

String normalizarNome(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[áàâãä]'), 'a')
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp('[íìîï]'), 'i')
    .replaceAll(RegExp('[óòôõö]'), 'o')
    .replaceAll(RegExp('[úùûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Acha por nome: igual (sem acento nem maiúscula) ou, se só um contém o trecho, ele.
({T? item, String? erro}) acharPorNome<T>(
    List<T> itens, String Function(T) nome, Object? busca, String oque) {
  final q = normalizarNome('${busca ?? ''}');
  if (q.isEmpty) return (item: null, erro: 'faltou dizer: $oque');
  var achados = itens.where((i) => normalizarNome(nome(i)) == q).toList();
  if (achados.isEmpty) {
    achados = itens.where((i) => normalizarNome(nome(i)).contains(q)).toList();
  }
  if (achados.length == 1) return (item: achados.single, erro: null);
  return (
    item: null,
    erro: achados.isEmpty
        ? '$oque "$busca" não existe'
        : 'mais de um(a) $oque com "$busca"',
  );
}

String idDaNota(Object? cmd) => 'ponte-$cmd';
String _digital(String texto) =>
    sha256.convert(utf8.encode(texto)).toString().substring(0, 16);

/// Aplica um pedido de NOTA/PROJETO em [projetos], mutando a lista no lugar (ela é
/// a mesma do Storage; ver AGENTS §8.5). Nunca lança. [digitais] guarda a digital
/// do texto de cada caixinha criada, para o "desfazer" não apagar algo já editado.
Resultado aplicarNota(
    List<Projeto> projetos, Map<String, dynamic> c, Map<String, String> digitais) {
  switch ('${c['op']}') {
    case 'proj_add':
      final nome = '${c['nome'] ?? ''}'.trim();
      if (nome.isEmpty) return (ok: false, msg: 'projeto sem nome');
      if (projetos.any((p) => normalizarNome(p.nome) == normalizarNome(nome))) {
        return (ok: false, msg: 'já existe o projeto "$nome"');
      }
      projetos.add(Projeto(id: idDaNota(c['id']), nome: nome));
      return (ok: true, msg: 'projeto "$nome" criado');

    case 'nota_add':
      final texto = Nota.normalizarTodos('${c['texto'] ?? ''}'.trim());
      if (texto.isEmpty) return (ok: false, msg: 'nota sem texto');
      if (texto.length > maxTextoNota) return (ok: false, msg: 'nota grande demais');
      final id = idDaNota(c['id']);
      if (_acharNota(projetos, id) != null) return (ok: true, msg: 'já estava anotado');
      final r = acharPorNome<Projeto>(projetos, (p) => p.nome, c['projeto'], 'projeto');
      var p = r.item;
      if (p == null) {
        // Cria só quando o pedido diz isso com todas as letras e o nome é novo
        // (nome ambíguo não vira projeto).
        if (c['novo'] != true || !r.erro!.contains('não existe')) {
          return (ok: false, msg: r.erro!);
        }
        p = Projeto(id: 'ponte-p-${c['id']}', nome: '${c['projeto']}'.trim());
      }
      var aba = 0;
      if ('${c['aba'] ?? ''}'.trim().isNotEmpty) {
        final alvo = p;
        final ra = acharPorNome<int>([for (var i = 0; i < alvo.qtdAbas; i++) i],
            alvo.nomeAba, c['aba'], 'aba');
        if (ra.item == null) return (ok: false, msg: '${ra.erro} em "${p.nome}"');
        aba = ra.item!;
      }
      if (r.item == null) projetos.add(p);
      // No FIM, como o botão "+": não muda a posição de nenhuma caixinha.
      p.notasDaAba(aba).add(Nota(id: id, texto: texto));
      digitais['${c['id']}'] = _digital(texto);
      return (ok: true, msg: 'anotado em "${p.nome}", aba ${p.nomeAba(aba)}');

    case 'nota_desfazer':
      final alvo = '${c['alvo'] ?? ''}';
      final achada = _acharNota(projetos, idDaNota(alvo));
      if (achada == null) return (ok: false, msg: 'essa caixinha não existe mais');
      final n = achada.nota;
      final mexida = digitais[alvo] != _digital(n.texto) ||
          n.concluida || n.links.isNotEmpty || (n.comentario ?? '').isNotEmpty;
      if (mexida) {
        return (ok: false, msg: 'a caixinha já foi mudada no app; apague por lá');
      }
      achada.lista.remove(n);
      // Fica a marca de "já aplicado": sem ela, um reenvio anotaria de novo.
      digitais[alvo] = '';
      return (ok: true, msg: 'caixinha tirada de "${achada.projeto.nome}"');
  }
  return (ok: false, msg: 'comando desconhecido "${c['op']}"');
}

({Projeto projeto, List<Nota> lista, Nota nota})? _acharNota(
    List<Projeto> projetos, String id) {
  for (final p in projetos) {
    for (var i = 0; i < p.qtdAbas; i++) {
      for (final n in p.notasDaAba(i)) {
        if (n.id == id) return (projeto: p, lista: p.notasDaAba(i), nota: n);
      }
    }
  }
  return null;
}

/// `AAAA-MM-DD HH:MM` no horário do aparelho; null se não for uma data real.
DateTime? lerQuando(Object? s) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})$')
      .firstMatch('${s ?? ''}'.trim());
  if (m == null) return null;
  final n = [for (var i = 1; i <= 5; i++) int.parse(m.group(i)!)];
  final d = DateTime(n[0], n[1], n[2], n[3], n[4]);
  final igual = d.year == n[0] && d.month == n[1] && d.day == n[2] &&
      d.hour == n[3] && d.minute == n[4];
  return igual ? d : null;
}

/// Confere um pedido de lembrete; devolve o erro ou null.
String? erroDoLembrete(Map<String, dynamic> c, DateTime agora) {
  final texto = '${c['texto'] ?? ''}'.trim();
  if (texto.isEmpty) return 'lembrete sem texto';
  if (texto.length > maxTextoLembrete) return 'texto do lembrete grande demais';
  if (!const {'none', 'diario', 'semanal'}.contains(c['repete'] ?? 'none')) {
    return 'repetição desconhecida "${c['repete']}"';
  }
  final q = lerQuando(c['quando']);
  if (q == null) return 'data inválida "${c['quando']}"';
  if (q.difference(agora) < const Duration(minutes: 1)) {
    return 'o horário já passou quando o app buscou o pedido';
  }
  return null;
}

String _iso(DateTime d) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${dois(d.month)}-${dois(d.day)} ${dois(d.hour)}:${dois(d.minute)}';
}

/// O que o chat pode ver. Sem o texto das notas (nem comentário, nem link).
Map<String, dynamic> fotoParaChat(
        List<Projeto> projetos, List<Lembrete> lembretes) =>
    {
      'versao': int.tryParse(appVersao.split('.').last) ?? 0,
      'projetos': [
        for (final p in projetos)
          {
            'nome': p.nome,
            'andamento': p.emAndamento,
            'trancado': p.temSenha,
            'abas': [
              for (var i = 0; i < p.qtdAbas; i++)
                {'nome': p.nomeAba(i), 'caixinhas': p.notasDaAba(i).length},
            ],
          },
      ],
      'lembretes': [
        for (final l in lembretes)
          {
            'id': l.id,
            'texto': l.texto,
            'quando': _iso(l.quando),
            'repete': l.recorrencia,
          },
      ],
    };

// ───────────────────────────── conexão ─────────────────────────────

({String url, String chave})? lerCodigo(String? codigo) {
  final i = codigo?.indexOf('|') ?? -1;
  if (i <= 0) return null;
  final url = codigo!.substring(0, i).trim().replaceAll(RegExp(r'/+$'), '');
  final chave = codigo.substring(i + 1).trim();
  if (!url.startsWith('https://') || chave.isEmpty) return null;
  return (url: url, chave: chave);
}

Future<String?> carregarCodigo() async =>
    (await SharedPreferences.getInstance()).getString(_chaveCodigo);

Future<void> salvarCodigo(String c) async {
  final p = await SharedPreferences.getInstance();
  c.trim().isEmpty
      ? await p.remove(_chaveCodigo)
      : await p.setString(_chaveCodigo, c.trim());
}

typedef Transporte = Future<Map<String, dynamic>> Function(
    String metodo, String caminho, [Object? corpo]);

Transporte _pelaRede(({String url, String chave}) cx) =>
    (metodo, caminho, [corpo]) async {
      final cli = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      try {
        final uri = Uri.parse('${cx.url}$caminho');
        final req = await (metodo == 'GET' ? cli.getUrl(uri) : cli.postUrl(uri))
            .timeout(const Duration(seconds: 10));
        req.headers.set('Authorization', 'Bearer ${cx.chave}');
        if (corpo != null) {
          req.headers.contentType = ContentType.json;
          req.add(utf8.encode(jsonEncode(corpo)));
        }
        final resp = await req.close().timeout(const Duration(seconds: 15));
        final txt = await resp.transform(utf8.decoder).join();
        if (resp.statusCode == 401) throw const HttpException('código recusado');
        if (resp.statusCode != 200) {
          throw HttpException('o servidor respondeu ${resp.statusCode}');
        }
        return jsonDecode(txt) as Map<String, dynamic>;
      } finally {
        cli.close(force: true);
      }
    };

Map<String, String> _lerAplicados(SharedPreferences p) {
  try {
    return (jsonDecode(p.getString(_chaveAplicados) ?? '{}') as Map)
        .map((k, v) => MapEntry('$k', '$v'));
  } catch (_) {
    return {};
  }
}

Future<Resultado> _aplicarLembrete(Map<String, dynamic> c) async {
  final s = LembretesService.instance;
  if (c['op'] == 'lemb_cancelar') {
    final l = s.pendentes.where((l) => '${l.id}' == '${c['alvo']}').firstOrNull;
    if (l == null) return (ok: false, msg: 'esse lembrete não existe mais');
    await s.cancelar(l.id);
    return (ok: true, msg: 'lembrete cancelado: ${l.texto}');
  }
  final erro = erroDoLembrete(c, DateTime.now());
  if (erro != null) return (ok: false, msg: erro);
  final l = await s.agendar(
    '${c['texto']}'.trim(),
    lerQuando(c['quando'])!.difference(DateTime.now()),
    recorrencia: '${c['repete'] ?? 'none'}',
  );
  return l == null
      ? (ok: false, msg: 'o app está sem permissão de notificação')
      : (ok: true, msg: 'lembrete marcado para ${_iso(l.quando)}');
}

bool _buscando = false;

/// Busca e aplica os pedidos. Devolve a frase para o dono, ou null se já havia uma
/// busca em curso.
Future<String?> sincronizarPonte({Transporte? transporte}) async {
  if (_buscando) return null;
  _buscando = true;
  try {
    var rede = transporte;
    if (rede == null) {
      final cx = lerCodigo(await carregarCodigo());
      if (cx == null) return 'Para ligar: Configurações → Chat do Claude.';
      rede = _pelaRede(cx);
    }
    final projetos = await Storage.instance.carregar();
    final pedidos = ((await rede('GET', '/pendentes'))['cmds'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    final prefs = await SharedPreferences.getInstance();
    final aplicados = _lerAplicados(prefs);
    final resultados = <Map<String, dynamic>>[];
    var falhas = 0;
    for (final c in pedidos) {
      final id = '${c['id']}';
      Resultado r;
      if (aplicados.containsKey(id)) {
        r = (ok: true, msg: 'já aplicado antes');
      } else {
        final deLembrete = '${c['op']}'.startsWith('lemb_');
        try {
          r = deLembrete ? await _aplicarLembrete(c) : aplicarNota(projetos, c, aplicados);
        } catch (e) {
          r = (ok: false, msg: 'não consegui aplicar: $e');
        }
        if (r.ok && !deLembrete) {
          await Storage.instance.salvar();
          ponteMudouNotas.value++;
        }
        if (!r.ok) falhas++;
        // Um por um, logo depois de aplicar: se o app fechar no meio, o pedido não
        // é aplicado de novo na próxima vez.
        aplicados.putIfAbsent(id, () => '');
        while (aplicados.length > _maxAplicados) {
          aplicados.remove(aplicados.keys.first);
        }
        await prefs.setString(_chaveAplicados, jsonEncode(aplicados));
      }
      resultados.add({'id': id, 'ok': r.ok, 'msg': r.msg});
    }
    if (resultados.isNotEmpty) await rede('POST', '/feito', {'resultados': resultados});
    await rede('POST', '/extrato',
        fotoParaChat(projetos, LembretesService.instance.pendentes));
    if (pedidos.isEmpty) return 'Nada novo do chat.';
    final bons = resultados.length - falhas;
    if (falhas == 0) return bons == 1 ? 'Chat: 1 pedido feito.' : 'Chat: $bons pedidos feitos.';
    return 'Chat: $bons feito(s), $falhas não deu(ram) certo. O chat explica.';
  } on SocketException {
    return 'Sem internet para falar com o chat.';
  } on HttpException catch (e) {
    return 'Chat: ${e.message}.';
  } catch (_) {
    return 'Não consegui falar com o chat.';
  } finally {
    _buscando = false;
  }
}
