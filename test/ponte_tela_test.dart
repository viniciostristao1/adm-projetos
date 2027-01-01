import 'dart:convert';
import 'dart:io';

import 'package:adm_projetos/limpeza_muse.dart';
import 'package:adm_projetos/models.dart';
import 'package:adm_projetos/ponte.dart';
import 'package:adm_projetos/projetos_screen.dart';
import 'package:adm_projetos/storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tela real de Projetos: puxar para baixo chama a ponte, e as Configurações têm
/// a seção do chat e os botões que saíram da Muse.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> abrir(WidgetTester tester, Map<String, Object> prefs) async {
    // Mais larga que o celular: a fonte dos testes ocupa o dobro da de verdade.
    tester.view.physicalSize = const Size(700, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(prefs);
    final dir = Directory.systemTemp.createTempSync('tkx_tela_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (c) async => dir.path);
    await Storage.instance.carregar();
    await Storage.instance.substituir([Projeto(id: 'a', nome: 'Horta')]);
    await tester.pumpWidget(const MaterialApp(home: ProjetosScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('puxar com um projeto só já chama a ponte; sem código, diz onde ligar',
      (tester) async {
    await abrir(tester, {});
    await tester.drag(find.text('Horta'), const Offset(0, 320));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Configurações → Chat do Claude'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('Configurações: ligar e desligar; conversas antigas aparecem no Backup',
      (tester) async {
    await abrir(tester, {
      chaveConversasMuse: jsonEncode([
        {'titulo': 'x', 'mensagens': [{'role': 'user', 'texto': 'oi', 'hora': 1}]},
      ]),
    });
    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();
    Future<void> tocar(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tocar(find.text('Chat do Claude'));
    await tester.enterText(find.widgetWithText(TextField, 'Código de conexão'), 'https://ex.com|abc');
    await tocar(find.text('Ligar'));
    expect(find.text('Ligado'), findsOneWidget);
    expect(lerCodigo(await carregarCodigo()), isNotNull);
    await tocar(find.text('Desligar'));
    expect(await carregarCodigo(), isNull);

    await tocar(find.text('Backup'));
    expect(find.text('Relatório de falhas'), findsOneWidget);
    expect(find.text('Salvar conversas da Muse'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
