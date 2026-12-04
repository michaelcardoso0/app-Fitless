import 'package:flutter/material.dart';

import '../home/home_page.dart';
import '../metas/metas_page.dart';
import '../perfil/perfil_page.dart';
import '../progresso/progresso_page.dart';
import '../treinos/treinos_page.dart';

/// Estrutura do app: 5 abas na barra inferior. Cada aba mantém seu estado ao trocar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _aba = 0;

  static const List<Widget> _paginas = [
    HomePage(),
    TreinosPage(),
    ProgressoPage(),
    MetasPage(),
    PerfilPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _aba, children: _paginas),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (i) => setState(() => _aba = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Treinos'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Progresso'),
          NavigationDestination(icon: Icon(Icons.track_changes), label: 'Metas'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
