import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/accent_controller.dart';
import '../../core/tokens.dart';
import '../../widgets/ritmo_card.dart';

/// Perfil > Aparência: escolher a cor de destaque, com prévia ao vivo.
class AparenciaPage extends StatelessWidget {
  const AparenciaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controle = context.watch<AccentController>();
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Aparência')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Prévia', style: texto.titleMedium),
          const SizedBox(height: 8),
          const _Previa(),
          const SizedBox(height: 24),
          Text('Cor de destaque', style: texto.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final p in accentPresets)
                _Bolinha(
                  preset: p,
                  selecionada: p.id == controle.preset.id,
                  aoTocar: () => controle.escolher(p),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'O fundo e as cores de sucesso, streak e alerta não mudam.',
            style: texto.bodyMedium?.copyWith(color: const Color(Tokens.textoApagado)),
          ),
        ],
      ),
    );
  }
}

class _Previa extends StatelessWidget {
  const _Previa();

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return RitmoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Treino de hoje',
              style: texto.bodySmall?.copyWith(color: const Color(Tokens.textoApagado))),
          const SizedBox(height: 4),
          Text('Peito e tríceps', style: texto.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          const LinearProgressIndicator(
            value: 0.6,
            minHeight: 8,
            borderRadius: BorderRadius.all(Radius.circular(4)),
            backgroundColor: Color(Tokens.borda),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: () {}, child: const Text('Começar treino')),
          ),
        ],
      ),
    );
  }
}

class _Bolinha extends StatelessWidget {
  const _Bolinha({required this.preset, required this.selecionada, required this.aoTocar});

  final AccentPreset preset;
  final bool selecionada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = Color(preset.cor);
    return Semantics(
      button: true,
      selected: selecionada,
      label: 'Cor ${preset.nome}',
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            InkWell(
              onTap: aoTocar,
              customBorder: const CircleBorder(),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cor,
                  shape: BoxShape.circle,
                  border: selecionada ? Border.all(color: Colors.white, width: 3) : null,
                  boxShadow: [BoxShadow(color: cor.withValues(alpha: 0.5), blurRadius: 12)],
                ),
                child: selecionada ? Icon(Icons.check, color: Color(preset.onAccent)) : null,
              ),
            ),
            const SizedBox(height: 6),
            Text(preset.nome,
                style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
