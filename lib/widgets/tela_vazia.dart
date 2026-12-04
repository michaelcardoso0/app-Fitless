import 'package:flutter/material.dart';

import '../core/tokens.dart';
import 'ritmo_card.dart';

/// Tela provisória: título + aviso da etapa em que ela será construída.
class TelaVazia extends StatelessWidget {
  const TelaVazia({
    super.key,
    required this.titulo,
    required this.descricao,
    required this.etapa,
  });

  final String titulo;
  final String descricao;
  final String etapa;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: texto.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            RitmoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(descricao, style: texto.bodyLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Esta tela será construída na $etapa.',
                    style: texto.bodyMedium?.copyWith(color: const Color(Tokens.textoApagado)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
