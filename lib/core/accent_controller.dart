import 'package:flutter/foundation.dart';

import '../data/repositories.dart';
import 'tokens.dart';

/// Guarda a cor de destaque escolhida e avisa o app quando ela muda.
class AccentController extends ChangeNotifier {
  AccentController({ConfigRepository? config}) : _config = config ?? ConfigRepository();

  final ConfigRepository _config;
  AccentPreset _preset = presetPadrao;

  AccentPreset get preset => _preset;

  /// Lê a cor salva no banco. Se falhar, mantém o Violeta (o app não deve travar por isso).
  Future<void> carregar() async {
    try {
      _preset = presetPorId(await _config.ler('cor_accent'));
    } catch (_) {
      _preset = presetPadrao;
    }
    notifyListeners();
  }

  Future<void> escolher(AccentPreset novo) async {
    if (novo.id == _preset.id) return;
    _preset = novo;
    notifyListeners(); // troca na hora; gravar vem depois
    try {
      await _config.gravar('cor_accent', novo.id);
    } catch (_) {
      // Sem salvar, a cor volta ao padrão na próxima abertura; o app continua funcionando.
    }
  }
}
