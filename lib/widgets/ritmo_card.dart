import 'package:flutter/material.dart';

import '../core/tokens.dart';

/// Card padrão do app: superfície escura, borda sutil, cantos arredondados.
class RitmoCard extends StatelessWidget {
  const RitmoCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(Tokens.superficie),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(Tokens.borda)),
      ),
      child: child,
    );
  }
}
