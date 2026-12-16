import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/shared/models/json_helpers.dart';

void main() {
  group('JsonHelpers.parseRequiredString', () {
    test('String değeri kabul eder', () {
      expect(
        JsonHelpers.parseRequiredString({'id': 'abc_123'}, 'id'),
        'abc_123',
      );
    });

    test('eksik, null, sayısal veya boolean değerlerde FormatException fırlatır', () {
      expect(
        () => JsonHelpers.parseRequiredString(<String, dynamic>{}, 'id'),
        throwsFormatException,
      );
      expect(
        () => JsonHelpers.parseRequiredString({'id': null}, 'id'),
        throwsFormatException,
      );
      expect(
        () => JsonHelpers.parseRequiredString({'id': 123}, 'id'),
        throwsFormatException,
      );
      expect(
        () => JsonHelpers.parseRequiredString({'id': true}, 'id'),
        throwsFormatException,
      );
    });
  });
}
