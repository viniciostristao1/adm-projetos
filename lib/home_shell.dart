import 'dart:ui';

import 'package:flutter/material.dart';

import 'cores.dart';
import 'models.dart';
import 'projeto_screen.dart';
import 'projetos_screen.dart';
import 'storage.dart';

/// Casca do app (V0.1.173): os destinos ficam numa BARRA FLUTUANTE inferior —
/// **Projetos** · **Estudos** (a aba Muse saiu na V0.1.239). Abrir um projeto
/// empilha uma rota cheia (a barra some, foco na tela); voltar traz a barra.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

enum _Aba { projetos, estudos }

class _HomeShellState extends State<HomeShell> {
  int _i = 0;

  /// true quando a aba Estudos está na RAIZ (grade). O PopScope externo só
  /// troca de aba nesse caso — senão os DOIS PopScopes (externo + interno)
  /// disparariam juntos e o gesto cairia em Projetos em vez da grade.
  final ValueNotifier<bool> _estudosNaRaiz = ValueNotifier<bool>(true);

  static const List<_Aba> _abas = _Aba.values;

  @override
  void dispose() {
    _estudosNaRaiz.dispose();
    super.dispose();
  }

  void _irPara(int i) {
    if (i == _i) return;
    setState(() => _i = i);
  }

  Widget _tela(_Aba aba) {
    switch (aba) {
      case _Aba.projetos:
        return const ProjetosScreen();
      case _Aba.estudos:
        return _EstudosTab(
          onVoltarNaRaiz: () => _irPara(0),
          naRaiz: _estudosNaRaiz,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final abas = _abas;
    // Cor do fundo REAL da tela (nos temas planos vem do scaffoldBackgroundColor;
    // casa com o fade da base p/ não criar uma faixa de cor diferente).
    final fundoTela = Theme.of(context).scaffoldBackgroundColor;
    // Voltar do sistema: fora da aba Projetos, volta para ela; nela, sai do app.
    // Na aba Estudos com algo aberto (pasta), o PopScope INTERNO trata (volta
    // à grade) e este externo fica quieto — senão os dois disparavam juntos.
    return PopScope(
      canPop: _i == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !mounted) return;
        final naRaizEstudos =
            _abas[_i] != _Aba.estudos || _estudosNaRaiz.value;
        if (naRaizEstudos) _irPara(0);
      },
      child: Scaffold(
        // Conteúdo passa ATRÁS da barra flutuante (não corta seco): o corpo vai até
        // o fim da tela e some por baixo da barra com um fade. `extendBody` também
        // injeta o padding da barra no MediaQuery, então os FABs/SafeArea das abas
        // sobem sozinhos p/ não ficar atrás dela. (V0.1.202)
        extendBody: true,
        body: Stack(
          children: [
            IndexedStack(index: _i, children: [for (final a in abas) _tela(a)]),
            // Fade na base: o conteúdo esmaece ao passar atrás da barra flutuante,
            // casando com a ponta escura do fundo (fundoFim). Não captura toque.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 96,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [fundoTela.withValues(alpha: 0), fundoTela],
                      stops: const [0, 0.85],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _BarraFlutuante(
          abas: abas,
          indice: _i,
          onSelecionar: _irPara,
        ),
      ),
    );
  }
}

/// Barra inferior com contorno próprio (flutua, não cola no fundo).
class _BarraFlutuante extends StatelessWidget {
  const _BarraFlutuante({
    required this.abas,
    required this.indice,
    required this.onSelecionar,
  });

  final List<_Aba> abas;
  final int indice;
  final ValueChanged<int> onSelecionar;

  @override
  Widget build(BuildContext context) {
    final app = Theme.of(context).extension<AppCores>() ?? AppCores.azul;
    final cs = Theme.of(context).colorScheme;
    // Temas "planos" (Ônix) usam borda de 1px em vez de sombra forte.
    // Os claros com cartões brancos (Creme/Papel) também: sombra preta sobre
    // fundo claro vaza para fora da barra e parece defeito.
    final plano = app == AppCores.onix ||
        app == AppCores.creme ||
        app == AppCores.papel;
    final fundoBarra = plano
        ? app.barraFerramentas
        : Color.alphaBlend(cs.onSurface.withValues(alpha: 0.04), cs.surface);
    // Translúcida (~55%): o conteúdo rolando por baixo aparece bem; o blur
    // reforçado mantém os ícones legíveis em todos os temas (a cor base já
    // vem do tema — vale p/ Claro, Escuro, Creme e os demais sem ajuste).
    final fundoTranslucido = fundoBarra.withValues(alpha: 0.55);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 58,
              decoration: BoxDecoration(
                color: fundoTranslucido,
                borderRadius: BorderRadius.circular(26),
                border: plano
                    ? Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.7))
                    : null,
                boxShadow: plano
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: _conteudoBarra(context, app, cs),
            ),
          ),
        ),
      ),
    );
  }

  Widget _conteudoBarra(
      BuildContext context, AppCores app, ColorScheme cs) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < abas.length; i++)
          Expanded(
            child: _ItemBarra(
              aba: abas[i],
              selecionado: i == indice,
              acento: app.fab,
              inativo: cs.onSurfaceVariant,
              onTap: () => onSelecionar(i),
            ),
          ),
      ],
    );
  }
}

class _ItemBarra extends StatelessWidget {
  const _ItemBarra({
    required this.aba,
    required this.selecionado,
    required this.acento,
    required this.inativo,
    required this.onTap,
  });

  final _Aba aba;
  final bool selecionado;
  final Color acento;
  final Color inativo;
  final VoidCallback onTap;

  String get _rotulo => switch (aba) {
    _Aba.projetos => 'Projetos',
    _Aba.estudos => 'Estudos',
  };

  @override
  Widget build(BuildContext context) {
    final cor = selecionado ? acento : inativo;
    final icone = Icon(
      aba == _Aba.projetos ? Icons.folder_outlined : Icons.menu_book_outlined,
      size: 26,
      color: cor,
    );
    // Proposta 04 eleita (laboratório): só ícones, sem rótulo — o Tooltip
    // mantém o nome acessível. O InkWell preenche a célula inteira (52px de
    // altura) e a pílula tem 36px: sobram 8px em cima/embaixo, e cada aba
    // mantém 48dp+ de toque. A pílula do indicador respeita a altura nova.
    return Tooltip(
      message: _rotulo,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Center(
          // Pílula de destaque atrás do ícone da aba ativa.
          child: Container(
            height: 36,
            width: 56,
            alignment: Alignment.center,
            decoration: selecionado
                ? BoxDecoration(
                    color: acento.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  )
                : null,
            child: icone,
          ),
        ),
      ),
    );
  }
}

/// Aba "Estudos": o projeto reservado "Estudos" embutido (modo pastas). Cria-o
/// na 1ª vez. É onde o usuário guarda resumos e textos de estudo.
class _EstudosTab extends StatefulWidget {
  const _EstudosTab({required this.onVoltarNaRaiz, required this.naRaiz});
  final VoidCallback onVoltarNaRaiz;
  final ValueNotifier<bool> naRaiz;

  @override
  State<_EstudosTab> createState() => _EstudosTabState();
}

class _EstudosTabState extends State<_EstudosTab> {
  static const String _nome = 'Estudos';
  Projeto? _proj;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final projetos = await Storage.instance.carregar();
    Projeto? achado;
    for (final p in projetos) {
      if (p.nome == _nome) {
        achado = p;
        break;
      }
    }
    if (achado == null) {
      achado = Projeto(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nome: _nome,
      );
      projetos.add(achado);
      await Storage.instance.salvar();
    }
    if (!mounted) return;
    setState(() => _proj = achado);
  }

  @override
  Widget build(BuildContext context) {
    final proj = _proj;
    if (proj == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // key por id: se o projeto for recriado, remonta a tela.
    return ProjetoScreen(
      key: ValueKey('estudos_${proj.id}'),
      projeto: proj,
      modoPastasInicial: true,
      embutido: true,
      onVoltarNaRaiz: widget.onVoltarNaRaiz,
      onNaGradeMudou: (v) => widget.naRaiz.value = v,
    );
  }
}
