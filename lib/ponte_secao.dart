import 'package:flutter/material.dart';

import 'editor.dart';
import 'ponte.dart';

/// Configurações → "Chat do Claude": onde o dono cola o código de conexão, uma vez.
/// Fica só neste aparelho (fora do backup e da nuvem).
class PonteSecao extends StatefulWidget {
  const PonteSecao({super.key});

  @override
  State<PonteSecao> createState() => _PonteSecaoState();
}

class _PonteSecaoState extends State<PonteSecao> {
  final _ctrl = TextEditingController();
  bool _ligado = false;

  @override
  void initState() {
    super.initState();
    carregarCodigo().then((c) {
      if (mounted) setState(() => _ligado = lerCodigo(c) != null);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _ligar() async {
    if (lerCodigo(_ctrl.text) == null) {
      mostrarAviso(context, 'Cole o código inteiro que o chat passou.');
      return;
    }
    await salvarCodigo(_ctrl.text);
    _ctrl.clear();
    if (mounted) setState(() => _ligado = true);
  }

  Future<void> _desligar() async {
    await salvarCodigo('');
    if (mounted) setState(() => _ligado = false);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_ligado)
          Row(
            children: [
              Icon(Icons.check_circle, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Ligado',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              TextButton(onPressed: _desligar, child: const Text('Desligar')),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: const InputDecoration(
                    hintText: 'Código de conexão',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _ligar, child: const Text('Ligar')),
            ],
          ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Peça no chat uma anotação ou um lembrete e puxe a tela de Projetos '
            'para baixo. O chat não vê o texto das suas notas.',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
