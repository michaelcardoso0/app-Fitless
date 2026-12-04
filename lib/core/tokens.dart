import 'dart:math' as math;

/// Tokens de cor do Ritmo. Dart puro (sem Flutter), por isso dá para testar sem emulador.
/// Valores em ARGB (int). No tema, use `Color(Tokens.fundo)`.
class Tokens {
  Tokens._();

  // Fixos: o usuário NÃO muda estes.
  static const int fundo = 0xFF0A0E27;
  static const int superficie = 0xFF0F1436;
  static const int borda = 0xFF1E2A5A;
  static const int marca = 0xFF5B36A6;
  static const int dado = 0xFF00F0FF; // timer, gráficos, números de cálculo
  static const int sucesso = 0xFF3FFF00;
  static const int streak = 0xFFFF5E00;
  static const int alerta = 0xFFFF007F;
  static const int conquista = 0xFFFFFF66;

  static const int textoPrincipal = 0xFFE8EBFF;
  static const int textoApagado = 0xFF9AA3C7;
  static const int textoEscuro = 0xFF050A1C; // texto sobre cores de destaque claras
  static const int branco = 0xFFFFFFFF;
}

/// Cor de destaque escolhida pelo usuário (Perfil > Aparência).
class AccentPreset {
  final String id; // gravado em config.cor_accent
  final String nome;
  final int cor;

  const AccentPreset(this.id, this.nome, this.cor);

  /// Texto/ícone sobre a cor de destaque: branco ou escuro, o que tiver mais contraste.
  int get onAccent => escolherTextoSobre(cor);
}

const List<AccentPreset> accentPresets = [
  AccentPreset('violeta', 'Violeta', 0xFF9D00FF), // padrão
  AccentPreset('cyan', 'Cyan', 0xFF00F0FF),
  AccentPreset('lima', 'Lima', 0xFF3FFF00),
  AccentPreset('magenta', 'Magenta', 0xFFFF007F),
  AccentPreset('laranja', 'Laranja', 0xFFFF5E00),
  AccentPreset('lemon', 'Lemon', 0xFFFFFF66),
];

AccentPreset get presetPadrao => accentPresets.first;

/// Id desconhecido ou nulo volta ao padrão (Violeta).
AccentPreset presetPorId(String? id) =>
    accentPresets.firstWhere((p) => p.id == id, orElse: () => accentPresets.first);

double _canal(int v) {
  final c = v / 255.0;
  return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

/// Luminância relativa (WCAG) de uma cor ARGB.
double luminancia(int argb) =>
    0.2126 * _canal((argb >> 16) & 0xFF) +
    0.7152 * _canal((argb >> 8) & 0xFF) +
    0.0722 * _canal(argb & 0xFF);

/// Razão de contraste (WCAG) entre duas cores: de 1 a 21.
double contraste(int a, int b) {
  final la = luminancia(a);
  final lb = luminancia(b);
  final alta = la > lb ? la : lb;
  final baixa = la > lb ? lb : la;
  return (alta + 0.05) / (baixa + 0.05);
}

int escolherTextoSobre(int fundo) =>
    contraste(fundo, Tokens.branco) >= contraste(fundo, Tokens.textoEscuro)
        ? Tokens.branco
        : Tokens.textoEscuro;
