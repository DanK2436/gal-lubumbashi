import 'package:flutter_test/flutter_test.dart';
import 'package:gal_admin/models.dart';

void main() {
  test('les titres deviennent des identifiants lisibles', () {
    expect(slugify('Étude de cas'), 'etude-de-cas');
  });
}
