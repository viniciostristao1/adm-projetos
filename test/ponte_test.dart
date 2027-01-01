import 'dart:convert';
import 'dart:io';

import 'package:adm_projetos/lembretes.dart';
import 'package:adm_projetos/models.dart';
import 'package:adm_projetos/ponte.dart';
import 'package:adm_projetos/storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ponte com o chat. Dados fictícios.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<Projeto> dados() => [
        Projeto(id: '1', nome: 'Reforma da casa', tarefas: [
          Nota(id: 'a', texto: 'segredo um'),
          Nota(id: 'b', texto: 'segredo dois', comentario: 'segredo três'),
        ], abasExtras: [AbaExtra(id: 'x', nome: 'Orçamento')]),
        Projeto(id: '2', nome: 'Viagem', senhaHash: 'h', senhaSalt: 's'),
        Projeto(id: '3', nome: 'Viagem longa'),
      ];
  Resultado nota(List<Projeto> p, Map<String, dynamic> c, [Map<String, String>? d]) =>
      aplicarNota(p, {'id': 'c1', 'op': 'nota_add', ...c}, d ?? {});

  group('anotar', () {
    test('entra no fim da aba e não mexe no que já existe', () {
      final p = dados();
      final antes = jsonEncode(p.first.tarefas.take(2).map((n) => n.toJson()).toList());
      final r = nota(p, {'projeto': 'reforma', 'texto': 'comprar tinta'});
      expect(r.ok, isTrue, reason: r.msg);
      expect(p.first.tarefas.map((n) => n.texto).last, 'comprar tinta');
      expect(jsonEncode(p.first.tarefas.take(2).map((n) => n.toJson()).toList()), antes);
    });

    test('nome igual vence o parecido; sem acento também acha a aba', () {
      final p = dados();
      expect(nota(p, {'projeto': 'viagem', 'texto': 'x'}).ok, isTrue);
      expect(p[1].tarefas, hasLength(1));
      expect(nota(p, {'id': 'c9', 'projeto': 'Reforma', 'aba': 'orcamento', 'texto': 'y'}).ok, isTrue);
      expect(p[0].abasExtras.single.notas.single.texto, 'y');
    });

    test('ambíguo, inexistente, aba errada ou vazio: recusa sem criar nada', () {
      final p = dados();
      final antes = jsonEncode(p.map((x) => x.toJson()).toList());
      expect(nota(p, {'projeto': 'via', 'texto': 'x', 'novo': true}).ok, isFalse);
      expect(nota(p, {'projeto': 'Horta', 'texto': 'x'}).ok, isFalse);
      expect(nota(p, {'projeto': 'Reforma', 'aba': 'zzz', 'texto': 'x'}).ok, isFalse);
      expect(nota(p, {'projeto': 'Horta', 'novo': true, 'aba': 'zzz', 'texto': 'x'}).ok, isFalse);
      expect(nota(p, {'projeto': 'Reforma', 'texto': '  '}).ok, isFalse);
      expect(jsonEncode(p.map((x) => x.toJson()).toList()), antes);
    });

    test('projeto novo só com o pedido explícito; repetir não duplica', () {
      final p = dados();
      final c = {'projeto': 'Horta', 'texto': 'x', 'novo': true};
      expect(nota(p, c).ok, isTrue);
      expect(nota(p, c).ok, isTrue);
      expect(p, hasLength(4));
      expect(p.last.tarefas, hasLength(1));
    });

    test('quadradinho ganha o seletor de texto (não vira emoji)', () {
      final p = dados();
      nota(p, {'projeto': 'Reforma', 'texto': '☐ tinta'});
      expect(p.first.tarefas.last.texto, '☐\uFE0E tinta');
    });
  });

  group('desfazer', () {
    Resultado desfazer(List<Projeto> p, Map<String, String> d) =>
        aplicarNota(p, {'id': 'c2', 'op': 'nota_desfazer', 'alvo': 'c1'}, d);

    test('tira só a caixinha que o chat criou', () {
      final p = dados();
      final d = <String, String>{};
      nota(p, {'projeto': 'Reforma', 'texto': 'x'}, d);
      expect(desfazer(p, d).ok, isTrue);
      expect(p.first.tarefas.map((n) => n.id), ['a', 'b']);
      expect(d.containsKey('c1'), isTrue, reason: 'um reenvio não pode anotar de novo');
    });

    test('caixinha já editada no app não é apagada', () {
      final p = dados();
      final d = <String, String>{};
      nota(p, {'projeto': 'Reforma', 'texto': 'x'}, d);
      p.first.tarefas.last.texto = 'x e mais coisa';
      expect(desfazer(p, d).ok, isFalse);
      expect(p.first.tarefas, hasLength(3));
    });

    test('nunca alcança caixinha do dono', () {
      final p = dados();
      final r = aplicarNota(p, {'id': 'c2', 'op': 'nota_desfazer', 'alvo': 'a'}, {});
      expect(r.ok, isFalse);
      expect(p.first.tarefas, hasLength(2));
    });
  });

  test('projeto: cria, recusa repetido e comando desconhecido', () {
    final p = dados();
    expect(aplicarNota(p, {'id': '9', 'op': 'proj_add', 'nome': 'Horta'}, {}).ok, isTrue);
    expect(aplicarNota(p, {'id': '8', 'op': 'proj_add', 'nome': 'horta'}, {}).ok, isFalse);
    expect(aplicarNota(p, {'id': '7', 'op': 'apagar_tudo'}, {}).ok, isFalse);
    expect(p, hasLength(4));
  });

  test('lembrete: confere texto, data real, futuro e repetição', () {
    final agora = DateTime(2027, 1, 10, 9);
    String? e(Map<String, dynamic> c) =>
        erroDoLembrete({'texto': 'pagar', 'quando': '2027-01-11 08:30', ...c}, agora);
    expect(e({}), isNull);
    expect(e({'repete': 'semanal'}), isNull);
    expect(e({'repete': 'mensal'}), isNotNull);
    expect(e({'texto': ''}), isNotNull);
    expect(e({'quando': '2027-02-30 08:00'}), isNotNull);
    expect(e({'quando': '2027-01-10 08:59'}), contains('já passou'));
  });

  test('a foto para o chat não leva texto, comentário nem senha', () {
    final f = jsonEncode(fotoParaChat(dados(), [
      Lembrete(id: 7, texto: 'pagar a luz', quando: DateTime(2027, 1, 11, 8, 30)),
    ]));
    expect(f, isNot(contains('segredo')));
    expect(f, isNot(contains('senha')));
    expect(f, contains('Reforma da casa'));
    expect(f, contains('2027-01-11 08:30'));
  });

  test('código de conexão: só https e com chave', () {
    expect(lerCodigo('https://ex.com/tkx/|abc')!.url, 'https://ex.com/tkx');
    for (final x in [null, '', 'https://ex.com', 'http://ex.com|a', 'https://ex.com|']) {
      expect(lerCodigo(x), isNull);
    }
  });

  group('busca completa (com o armazenamento de verdade)', () {
    late Directory dir;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('tkx_ponte_');
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'),
              (c) async => dir.path);
      File('${dir.path}/adm_projetos.json').writeAsStringSync(jsonEncode(
          {'atualizadoEm': 1, 'projetos': dados().map((p) => p.toJson()).toList()}));
      Storage.instance.reiniciarParaTeste();
    });
    tearDown(() {
      Storage.instance.reiniciarParaTeste();
      dir.deleteSync(recursive: true);
    });

    test('grava, confirma, manda a foto; e não duplica se a confirmação cair', () async {
      final caixa = [
        {'id': 'n1', 'op': 'nota_add', 'projeto': 'Reforma', 'texto': 'tinta'},
        {'id': 'n2', 'op': 'nota_add', 'projeto': 'nada', 'texto': 'y'},
      ];
      var cair = true;
      final chamadas = <String, Object?>{};
      Future<Map<String, dynamic>> rede(String m, String rota, [Object? corpo]) async {
        if (rota == '/pendentes') return {'cmds': caixa};
        if (rota == '/feito' && cair) throw const SocketException('caiu');
        chamadas[rota] = corpo;
        return {'ok': true};
      }

      expect(await sincronizarPonte(transporte: rede), contains('Sem internet'));
      cair = false;
      await sincronizarPonte(transporte: rede);

      final disco = File('${dir.path}/adm_projetos.json').readAsStringSync();
      expect('tinta'.allMatches(disco), hasLength(1));
      expect(disco, contains('segredo dois'));
      final res = ((chamadas['/feito'] as Map)['resultados'] as List).cast<Map>();
      expect(res.map((r) => r['id']), ['n1', 'n2']);
      expect((chamadas['/extrato'] as Map)['projetos'], hasLength(3));
    });
  });
}
