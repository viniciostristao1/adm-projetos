import 'dart:convert';
import 'dart:io';

import 'package:adm_projetos/limpeza_muse.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('conversas antigas saem em texto, a mais nova primeiro, e ficam no aparelho', () async {
    Map conv(String t, int em, String msg) => {
          'titulo': t,
          'atualizadaEm': em,
          'mensagens': [
            {'role': 'user', 'texto': msg, 'hora': em},
            {'role': 'assistant', 'texto': 'resposta', 'hora': em},
          ],
        };
    SharedPreferences.setMockInitialValues({
      chaveConversasMuse: jsonEncode([conv('Velha', 1000, 'oi'), conv('Nova', 2000, 'olá')]),
    });
    final t = (await conversasDaMuseEmTexto())!;
    expect(t.indexOf('Nova'), lessThan(t.indexOf('Velha')));
    expect(t, allOf(contains('Eu ·'), contains('Muse ·'), contains('resposta')));
    expect((await SharedPreferences.getInstance()).getString(chaveConversasMuse), isNotNull);
  });

  test('sem conversa, vazia ou ilegível: null (o botão não aparece)', () async {
    for (final v in <Map<String, Object>>[
      {},
      {chaveConversasMuse: '[]'},
      {chaveConversasMuse: '{quebrado'},
    ]) {
      SharedPreferences.setMockInitialValues(v);
      expect(await conversasDaMuseEmTexto(), isNull);
    }
  });

  test('apaga só a pasta da voz; os projetos ficam', () async {
    final dir = Directory.systemTemp.createTempSync('tkx_limpeza_');
    addTearDown(() => dir.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (c) async => dir.path);
    Directory('${dir.path}/tts_dii/x').createSync(recursive: true);
    final dados = File('${dir.path}/adm_projetos.json')..writeAsStringSync('[]');
    await apagarVozDaMuse();
    expect(Directory('${dir.path}/tts_dii').existsSync(), isFalse);
    expect(dados.existsSync(), isTrue);
  });
}
