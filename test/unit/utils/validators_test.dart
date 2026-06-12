import 'package:aove360/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validator', () {
    test('accepts valid email, password and checkout fields', () {
      expect(Validator.validateEmail('cliente@example.com'), isNull);
      expect(Validator.validatePassword('Clave123'), isNull);
      expect(Validator.validateCheckoutFullName('Carlos Martin'), isNull);
      expect(Validator.validateCheckoutAddress('Calle Demo 12'), isNull);
      expect(Validator.validateCheckoutCity('Caceres'), isNull);
      expect(Validator.validateCheckoutPostalCode('10200'), isNull);
      expect(Validator.validateCheckoutProvince('Caceres'), isNull);
      expect(Validator.validateCheckoutCountry('Espana'), isNull);
      expect(Validator.validateCheckoutPhone('+34 600 000 000'), isNull);
    });

    test('rejects required and malformed auth inputs', () {
      expect(Validator.validateEmail(''), contains('obligatorio'));
      expect(Validator.validateEmail('cliente@'), contains('email'));
      expect(Validator.validateLoginPassword(''), contains('obligatorio'));
      expect(Validator.validatePassword('abc'), contains('al menos'));
      expect(Validator.validatePassword('abcdef'), contains('may'));
      expect(Validator.validatePassword('ABCDEF'), contains('min'));
      expect(Validator.validatePassword('Abcdef'), contains('n'));
      expect(
        Validator.validateConfirmPassword('Clave124', 'Clave123'),
        contains('no coinciden'),
      );
    });

    test('rejects checkout edge cases without touching external services', () {
      expect(Validator.validateCheckoutFullName('A1'), contains('nombre'));
      expect(Validator.validateCheckoutAddress('Av'), contains('direcci'));
      expect(Validator.validateCheckoutCity('M4drid'), contains('ciudad'));
      expect(Validator.validateCheckoutPostalCode('!'), contains('postal'));
      expect(
        Validator.validateCheckoutProvince('C4ceres'),
        contains('provincia'),
      );
      expect(Validator.validateCheckoutCountry('E5'), contains('pa'));
      expect(Validator.validateCheckoutPhone('123'), contains('tel'));
    });
  });
}
