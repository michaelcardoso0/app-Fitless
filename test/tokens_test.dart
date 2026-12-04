import 'package:flutter_test/flutter_test.dart';
import 'package:ritmo/core/tokens.dart';

void main() {
  test('são 6 presets e o Violeta é o padrão', () {
    expect(accentPresets.length, 6);
    expect(presetPadrao.id, 'violeta');
    expect(presetPadrao.cor, 0xFF9D00FF);
  });

  test('cores dos presets batem com as definidas no 01_definicao.md', () {
    final esperado = {
      'violeta': 0xFF9D00FF,
      'cyan': 0xFF00F0FF,
      'lima': 0xFF3FFF00,
      'magenta': 0xFFFF007F,
      'laranja': 0xFFFF5E00,
      'lemon': 0xFFFFFF66,
    };
    for (final p in accentPresets) {
      expect(p.cor, esperado[p.id]);
    }
  });

  test('o texto sobre cada preset tem contraste mínimo de 4,5:1', () {
    for (final p in accentPresets) {
      expect(contraste(p.cor, p.onAccent) >= 4.5, isTrue);
    }
  });

  test('só o Violeta usa texto branco; os demais usam texto escuro', () {
    for (final p in accentPresets) {
      expect(p.onAccent, p.id == 'violeta' ? Tokens.branco : Tokens.textoEscuro);
    }
  });

  test('id desconhecido ou nulo volta ao Violeta', () {
    expect(presetPorId('xyz').id, 'violeta');
    expect(presetPorId(null).id, 'violeta');
    expect(presetPorId('lima').id, 'lima');
  });

  test('texto principal e apagado são legíveis no fundo e na superfície', () {
    for (final texto in [Tokens.textoPrincipal, Tokens.textoApagado]) {
      expect(contraste(texto, Tokens.fundo) >= 4.5, isTrue);
      expect(contraste(texto, Tokens.superficie) >= 4.5, isTrue);
    }
  });
}
