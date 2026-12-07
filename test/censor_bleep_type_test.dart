import 'package:dart_profanity/dart_profanity.dart';
import 'package:test/test.dart';

void main() {
  group('CensorBleepType.mask', () {
    group('with CensorBleepType.asterisk', () {
      test('generates matching number of asterisks', () {
        expect(CensorBleepType.asterisk.mask(1), equals('*'));
        expect(CensorBleepType.asterisk.mask(7), equals('*******'));
      });

      test('returns empty string for zero or negative lengths', () {
        expect(CensorBleepType.asterisk.mask(0), isEmpty);
        expect(CensorBleepType.asterisk.mask(-3), isEmpty);
      });
    });

    group('with CensorBleepType.random', () {
      test('generates random ASCII characters of identical length', () {
        final result = CensorBleepType.random.mask(9);

        expect(result.length, equals(9));
        expect(result, isNot(contains('*')));
        for (final codeUnit in result.codeUnits) {
          expect(codeUnit, inInclusiveRange(89, 121));
        }
      });

      test('returns empty string for zero or negative lengths', () {
        expect(CensorBleepType.random.mask(0), isEmpty);
        expect(CensorBleepType.random.mask(-5), isEmpty);
      });
    });
  });
}
