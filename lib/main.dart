import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/accent_controller.dart';
import 'core/app_theme.dart';
import 'features/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final accent = AccentController();
  await accent.carregar();
  runApp(ChangeNotifierProvider<AccentController>.value(
    value: accent,
    child: const RitmoApp(),
  ));
}

class RitmoApp extends StatelessWidget {
  const RitmoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final preset = context.watch<AccentController>().preset;
    return MaterialApp(
      title: 'Ritmo',
      debugShowCheckedModeBanner: false,
      theme: construirTema(preset),
      home: const AppShell(),
    );
  }
}
