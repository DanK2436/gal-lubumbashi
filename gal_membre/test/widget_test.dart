import 'package:flutter_test/flutter_test.dart';
import 'package:gal_membre/theme.dart';

void main() {
  test('le copyright part de 2025', () {
    expect(galCopyright(), contains('2025'));
    expect(galCopyright(), contains('GAL - Groupement des Artisans de Lubumbashi'));
  });
}
