import 'package:flutter/material.dart';

import '../../widgets/tela_vazia.dart';

class TreinosPage extends StatelessWidget {
  const TreinosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TelaVazia(
      titulo: 'Treinos',
      descricao: 'Meus treinos, exemplos, histórico e a sessão de treino.',
      etapa: 'Etapa 4',
    );
  }
}
