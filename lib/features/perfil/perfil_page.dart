import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/accent_controller.dart';
import '../../core/tokens.dart';
import '../../widgets/ritmo_card.dart';
import 'aparencia_page.dart';

/// Perfil (versão da Etapa 3): só a lista de opções; "Aparência" já funciona.
class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  void _emBreve(BuildContext context) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Em breve, em uma próxima etapa.')));
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final preset = context.watch<AccentController>().preset;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        children: [
          Text('Perfil', style: texto.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          RitmoCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _Linha(
                    icone: Icons.person_outline,
                    titulo: 'Dados pessoais',
                    aoTocar: () => _emBreve(context)),
                _Linha(
                    icone: Icons.notifications_none,
                    titulo: 'Notificações',
                    aoTocar: () => _emBreve(context)),
                _Linha(
                  icone: Icons.palette_outlined,
                  titulo: 'Aparência',
                  detalhe: preset.nome,
                  corDetalhe: Color(preset.cor),
                  aoTocar: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const AparenciaPage())),
                ),
                _Linha(
                    icone: Icons.cloud_upload_outlined,
                    titulo: 'Backup e exportar',
                    aoTocar: () => _emBreve(context)),
                _Linha(
                    icone: Icons.info_outline,
                    titulo: 'Sobre o app',
                    aoTocar: () => _emBreve(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.icone,
    required this.titulo,
    required this.aoTocar,
    this.detalhe,
    this.corDetalhe,
  });

  final IconData icone;
  final String titulo;
  final VoidCallback aoTocar;
  final String? detalhe;
  final Color? corDetalhe;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 56,
      leading: Icon(icone, color: Theme.of(context).colorScheme.primary),
      title: Text(titulo),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (detalhe != null) ...[
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: corDetalhe, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(detalhe!, style: const TextStyle(color: Color(Tokens.textoApagado))),
            const SizedBox(width: 4),
          ],
          const Icon(Icons.chevron_right, color: Color(Tokens.textoApagado)),
        ],
      ),
      onTap: aoTocar,
    );
  }
}
