import 'package:flutter_test/flutter_test.dart';
import 'package:smart_chip_field/smart_chip_field.dart';

void main() {
  group('ChipValidators', () {
    test('email validator accepts valid emails', () {
      expect(ChipValidators.email('test@example.com'), null);
      expect(ChipValidators.email('user123@domain.co.uk'), null);
      expect(ChipValidators.email('first.last@company.org'), null);
    });

    test('email validator rejects invalid emails', () {
      expect(ChipValidators.email('notanemail'), isNotNull);
      expect(ChipValidators.email('@example.com'), isNotNull);
      expect(ChipValidators.email('test@'), isNotNull);
      expect(ChipValidators.email('test..user@example.com'), isNotNull);
    });

    test('noSpaces validator works', () {
      expect(ChipValidators.noSpaces('validtag'), null);
      expect(ChipValidators.noSpaces('invalid tag'), isNotNull);
    });

    test('minLength validator works', () {
      final validator = ChipValidators.minLength(5);
      expect(validator('test'), isNotNull);
      expect(validator('testing'), null);
    });

    test('maxLength validator works', () {
      final validator = ChipValidators.maxLength(5);
      expect(validator('test'), null);
      expect(validator('toolong'), isNotNull);
    });

    test('combine validators works', () {
      final validator = ChipValidators.combine([
        ChipValidators.noSpaces,
        ChipValidators.minLength(3),
      ]);

      expect(validator('ab'), isNotNull); // Too short
      expect(validator('a b'), isNotNull); // Has space
      expect(validator('valid'), null); // Valid
    });
  });
}
