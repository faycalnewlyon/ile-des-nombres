import 'package:flutter_test/flutter_test.dart';
import 'package:ile_des_nombres/l10n.dart';

void main() {
  test('les traductions remplacent les paramètres', () {
    expect(tr('fr', 'level', {'n': 3}), 'Niveau 3');
    expect(tr('en', 'level', {'n': 3}), 'Level 3');
    expect(tr('es', 'level', {'n': 3}), 'Nivel 3');
  });
}
