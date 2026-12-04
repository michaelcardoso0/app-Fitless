import 'package:flutter/material.dart';

import '../../widgets/tela_vazia.dart';

class ProgressoPage extends StatelessWidget {
  const ProgressoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TelaVazia(
      titulo: 'Progresso',
      descricao: 'Gráfico de peso, IMC e medidas corporais.',
      etapa: 'Etapa 5',
    );
  }
}
