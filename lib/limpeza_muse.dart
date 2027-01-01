import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// O que a Muse (chat, até a V0.1.238) deixou no aparelho.
///
/// As CONVERSAS são conteúdo do usuário: ficam onde estavam e podem ser salvas
/// num arquivo de texto (Configurações → Backup). O modelo de voz baixado era só
/// um arquivo do app (dezenas de MB): é apagado.
const String chaveConversasMuse = 'taskix_muse_convs_v1';
const String _chaveConversaUnica = 'taskix_chat_v1';

/// Todas as conversas em texto simples (a mais recente primeiro), ou null se não
/// há nenhuma. Nunca lança: o que não der para ler fica de fora.
Future<String?> conversasDaMuseEmTexto() async {
  try {
    final p = await SharedPreferences.getInstance();
    final conversas = <({String titulo, int em, List msgs})>[];
    final atual = p.getString(chaveConversasMuse);
    if (atual != null && atual.isNotEmpty) {
      for (final c in (jsonDecode(atual) as List).whereType<Map>()) {
        conversas.add((
          titulo: '${c['titulo'] ?? 'Conversa'}',
          em: (c['atualizadaEm'] as num?)?.toInt() ?? 0,
          msgs: (c['mensagens'] as List?) ?? const [],
        ));
      }
    }
    final unica = p.getString(_chaveConversaUnica);
    if (unica != null && unica.isNotEmpty) {
      conversas.add(
          (titulo: 'Conversa anterior', em: 0, msgs: jsonDecode(unica) as List));
    }
    conversas.sort((a, b) => b.em.compareTo(a.em));
    final buf = StringBuffer();
    for (final c in conversas) {
      if (c.msgs.isEmpty) continue;
      buf.writeln('=== ${c.titulo} ===');
      for (final m in c.msgs.whereType<Map>()) {
        final d = DateTime.fromMillisecondsSinceEpoch(
            (m['hora'] as num?)?.toInt() ?? 0);
        String dois(int n) => n.toString().padLeft(2, '0');
        buf
          ..writeln()
          ..writeln('${m['role'] == 'user' ? 'Eu' : 'Muse'} · '
              '${dois(d.day)}/${dois(d.month)}/${d.year} '
              '${dois(d.hour)}:${dois(d.minute)}')
          ..writeln('${m['texto'] ?? ''}');
      }
      buf.writeln();
    }
    final t = buf.toString().trim();
    return t.isEmpty ? null : t;
  } catch (_) {
    return null;
  }
}

/// Apaga o modelo de voz que a Muse baixava (`<documentos>/tts_dii`). Não toca em
/// mais nada da pasta: é lá que mora o `adm_projetos.json`.
Future<void> apagarVozDaMuse() async {
  try {
    final base = await getApplicationDocumentsDirectory();
    final d = Directory('${base.path}/tts_dii');
    if (d.existsSync()) await d.delete(recursive: true);
  } catch (_) {}
}
