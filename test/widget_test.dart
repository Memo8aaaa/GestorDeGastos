import 'package:finalproject/auth_errors.dart';
import 'package:finalproject/screens/expenses_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parsearCentavos', () {
    test('acepta enteros y decimales con punto o coma', () {
      expect(parsearCentavos('12'), 1200);
      expect(parsearCentavos('12.5'), 1250);
      expect(parsearCentavos('12,05'), 1205);
      expect(parsearCentavos(' 0.99 '), 99);
    });
    test('rechaza entradas inválidas', () {
      expect(parsearCentavos(''), isNull);
      expect(parsearCentavos('-5'), isNull);
      expect(parsearCentavos('1.234'), isNull);
      expect(parsearCentavos('abc'), isNull);
      expect(parsearCentavos('1e5'), isNull);
      expect(parsearCentavos('1234567890'), isNull);
    });
  });

  test('formatearMonto', () {
    expect(formatearMonto(0), '\$0.00');
    expect(formatearMonto(1250), '\$12.50');
    expect(formatearMonto(123456789), '\$1,234,567.89');
  });

  test('sugerirCorreo', () {
    expect(sugerirCorreo('emi@gamil.com'), 'emi@gmail.com');
    expect(sugerirCorreo(' Luna@Hotmal.com '), 'luna@hotmail.com');
    expect(sugerirCorreo('emi@gmail.com'), isNull);
    expect(sugerirCorreo('emi@empresa.mx'), isNull);
    expect(sugerirCorreo('sinarroba'), isNull);
  });

  test('validadores de auth', () {
    expect(validarEmail('a@b.co'), isNull);
    expect(validarEmail('malo'), isNotNull);
    expect(validarPassword('12345'), isNotNull);
    expect(validarPassword('123456'), isNull);
  });
}
