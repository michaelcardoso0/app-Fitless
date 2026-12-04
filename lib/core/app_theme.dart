import 'package:flutter/material.dart';

import 'tokens.dart';

/// Tema escuro do Ritmo. Só o destaque (accent) muda; fundo e cores semânticas são fixos.
ThemeData construirTema(AccentPreset preset) {
  final accent = Color(preset.cor);
  final onAccent = Color(preset.onAccent);
  const apagado = Color(Tokens.textoApagado);
  const principal = Color(Tokens.textoPrincipal);

  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  final esquema = ColorScheme.dark(
    primary: accent,
    onPrimary: onAccent,
    secondary: accent,
    onSecondary: onAccent,
    surface: const Color(Tokens.superficie),
    onSurface: principal,
    error: const Color(Tokens.alerta),
  );

  return base.copyWith(
    colorScheme: esquema,
    scaffoldBackgroundColor: const Color(Tokens.fundo),
    textTheme: base.textTheme.apply(bodyColor: principal, displayColor: principal),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(Tokens.fundo),
      foregroundColor: principal,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(Tokens.superficie),
      indicatorColor: accent.withValues(alpha: 0.2),
      labelTextStyle: WidgetStateProperty.resolveWith((estados) {
        final ativo = estados.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: ativo ? FontWeight.w600 : FontWeight.w400,
          color: ativo ? accent : apagado,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((estados) {
        final ativo = estados.contains(WidgetState.selected);
        return IconThemeData(color: ativo ? accent : apagado);
      }),
    ),
  );
}
