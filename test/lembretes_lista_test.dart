import 'dart:convert';

import 'package:adm_projetos/lembretes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('id do botão "Feito" é estável (notificações já agendadas dependem dele)', () {
    expect(LembretesService.acaoFeitoId, 'feito');
  });

  // Até a V0.1.238 o recorrente sumia da lista ao reabrir o app, mas continuava
  // tocando: não havia como cancelar.
  test('ao reabrir, o recorrente fica na lista; o avulso vencido sai', () async {
    final ontem = DateTime.now().subtract(const Duration(days: 1));
    final amanha = DateTime.now().add(const Duration(days: 1));
    SharedPreferences.setMockInitialValues({
      'lembretes_pendentes_v1': jsonEncode([
        Lembrete(id: 1, texto: 'todo dia', quando: ontem, recorrencia: 'diario').toJson(),
        Lembrete(id: 2, texto: 'vencido', quando: ontem).toJson(),
        Lembrete(id: 3, texto: 'por vir', quando: amanha).toJson(),
      ]),
    });
    await LembretesService.instance.recarregar();
    expect(LembretesService.instance.pendentes.map((l) => l.id), [1, 3]);
    final salvo = (await SharedPreferences.getInstance()).getString('lembretes_pendentes_v1')!;
    expect(salvo, contains('todo dia'));
    expect(salvo, isNot(contains('vencido')));
  });
}
