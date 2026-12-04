import 'package:flutter/material.dart';

import '../../widgets/tela_vazia.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TelaVazia(
      titulo: 'Home',
      descricao: 'Resumo do dia, streak e nível, peso atual e próximo treino.',
      etapa: 'Etapa 7 (gamificação) e nas etapas de treinos e progresso',
    );
  }
}
