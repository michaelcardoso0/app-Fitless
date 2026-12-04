import 'package:flutter/material.dart';

import '../../widgets/tela_vazia.dart';

class MetasPage extends StatelessWidget {
  const MetasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TelaVazia(
      titulo: 'Metas',
      descricao: 'Meta de peso, TMB, déficit e meta calórica diária.',
      etapa: 'Etapa 6',
    );
  }
}
