// Guarda da documentação (padrão de projetos, 2026-12-02).
//
// Falha se o AGENTS.md sair da numeração §0–§8, se uma citação "AGENTS §N" apontar para seção
// que não existe, se um link relativo dos docs vivos quebrar, se uma skill não estiver ligada no
// AGENTS, se o CLAUDE.md passar de 15 linhas ou se a versão do §7 não for a do pubspec.
// Só lê arquivos (cwd = raiz do projeto, como no `flutter test`). Não toca em dados do usuário.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const vivos = [
  'AGENTS.md',
  'CLAUDE.md',
  'README.md',
  'MUSE.md',
  'PROTOCOLO_VPS.md',
  'APRENDIZADOS.md',
];

String ler(String rel) => File(rel).readAsStringSync();

/// Números das seções "## N." do AGENTS.
Set<String> secoesDoAgents(String texto) =>
    RegExp(r'^## (\d)\.', multiLine: true).allMatches(texto).map((m) => m.group(1)!).toSet();

/// Citações "AGENTS §N" / "AGENTS.md §N" (e "AGENTS §a/§b") que apontam para seção inexistente.
/// Não pega "MUSE.md §N" (numeração própria do MUSE.md).
List<String> citacoesInvalidas(String texto, Set<String> validas) {
  final ruins = <String>[];
  final re = RegExp(r'AGENTS(?:\.md)?`?\s*(§ ?\d+(?:\s*[/,]\s*§ ?\d+)*)');
  for (final m in re.allMatches(texto)) {
    for (final n in RegExp(r'§ ?(\d+)').allMatches(m.group(1)!)) {
      if (!validas.contains(n.group(1))) ruins.add(m.group(0)!);
    }
  }
  return ruins;
}

/// Links relativos "](alvo)" que não existem a partir de [base].
List<String> linksQuebrados(String texto, Directory base) {
  final ruins = <String>[];
  for (final m in RegExp(r'\]\(([^)#\s]+)(?:#[^)]*)?\)').allMatches(texto)) {
    final alvo = m.group(1)!;
    if (alvo.startsWith('http://') || alvo.startsWith('https://') || alvo.startsWith('mailto:')) continue;
    final f = File('${base.path}/$alvo');
    if (!f.existsSync() && !Directory('${base.path}/$alvo').existsSync()) ruins.add(alvo);
  }
  return ruins;
}

String versaoDoPubspec(String yaml) {
  final m = RegExp(r'^version:\s*(\d+\.\d+\.\d+)\+\d+\s*$', multiLine: true).firstMatch(yaml);
  if (m == null) throw FormatException('pubspec sem "version: X.Y.Z+N"');
  return m.group(1)!;
}

String versaoDoEstado(String agents) {
  final m = RegExp(r'`pubspec\.yaml` `(\d+\.\d+\.\d+)\+\d+`').firstMatch(agents);
  if (m == null) throw FormatException('AGENTS §7 sem "`pubspec.yaml` `X.Y.Z+N`"');
  return m.group(1)!;
}

void main() {
  test('AGENTS tem as seções §0 a §8', () {
    expect(secoesDoAgents(ler('AGENTS.md')), '012345678'.split('').toSet());
  });

  test('CLAUDE.md tem no máximo 15 linhas e aponta para o AGENTS', () {
    final t = ler('CLAUDE.md');
    expect(t.trimRight().split('\n').length, lessThanOrEqualTo(15));
    expect(t, contains('AGENTS.md'));
  });

  test('arquivos do padrão existem e não há INICIO.md', () {
    expect(File('PROTOCOLO_VPS.md').existsSync(), isTrue);
    expect(File('README.md').existsSync(), isTrue);
    expect(File('INICIO.md').existsSync(), isFalse);
  });

  test('citações "AGENTS §N" apontam para seção existente', () {
    final validas = secoesDoAgents(ler('AGENTS.md'));
    final skills = Directory('.claude/skills')
        .listSync()
        .whereType<Directory>()
        .map((d) => '${d.path}/SKILL.md')
        .toList();
    final ruins = <String, List<String>>{};
    for (final rel in [...vivos, ...skills]) {
      final r = citacoesInvalidas(ler(rel), validas);
      if (r.isNotEmpty) ruins[rel] = r;
    }
    expect(ruins, isEmpty, reason: 'citações a seção inexistente do AGENTS: $ruins');
  });

  test('links relativos dos docs vivos existem', () {
    final ruins = <String, List<String>>{};
    for (final rel in vivos) {
      final r = linksQuebrados(ler(rel), Directory('.'));
      if (r.isNotEmpty) ruins[rel] = r;
    }
    expect(ruins, isEmpty, reason: 'links quebrados: $ruins');
  });

  test('cada skill tem frontmatter certo e está ligada no AGENTS', () {
    final agents = ler('AGENTS.md');
    final pastas = Directory('.claude/skills').listSync().whereType<Directory>().toList();
    expect(pastas, isNotEmpty);
    for (final p in pastas) {
      final nome = p.path.split('/').last;
      final fm = RegExp(r'^---\nname: (.+)\ndescription: (.+)\n---').firstMatch(ler('${p.path}/SKILL.md'));
      expect(fm, isNotNull, reason: '$nome: frontmatter inválido');
      expect(fm!.group(1)!.trim(), nome, reason: '$nome: name != pasta');
      expect(agents, contains('.claude/skills/$nome/SKILL.md'), reason: '$nome não está ligada no AGENTS');
    }
  });

  test('versão do §7 do AGENTS = versão do pubspec', () {
    expect(versaoDoEstado(ler('AGENTS.md')), versaoDoPubspec(ler('pubspec.yaml')),
        reason: 'AGENTS §7 com versão diferente do pubspec — atualize o §7 (AGENTS §5)');
  });

  test('o guarda reprova casos ruins', () {
    final validas = '012345678'.split('').toSet();
    expect(citacoesInvalidas('veja AGENTS §9', validas), ['AGENTS §9']);
    expect(citacoesInvalidas('veja `AGENTS.md` §6 e AGENTS §1/§12', validas), isNotEmpty);
    expect(citacoesInvalidas('AGENTS §4, AGENTS.md §8 e MUSE.md §9', validas), isEmpty);
    expect(secoesDoAgents('## 1. a\n## 3. b\n'), isNot('012345678'.split('').toSet()));
    expect(linksQuebrados('[x](arquivo_que_nao_existe_123.md)', Directory('.')), ['arquivo_que_nao_existe_123.md']);
    expect(linksQuebrados('[x](https://exemplo.com) [y](AGENTS.md#a)', Directory('.')), isEmpty);
    expect(() => versaoDoPubspec('name: x\nversion: 1.0\n'), throwsFormatException);
    expect(versaoDoPubspec('version: 0.1.239+239\n'), '0.1.239');
    expect(versaoDoEstado('- `pubspec.yaml` `0.1.230+230` = x') == '0.1.238', isFalse);
  });
}
