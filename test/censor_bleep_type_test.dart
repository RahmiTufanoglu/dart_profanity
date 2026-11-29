import 'package:dart_profanity/dart_profanity.dart';
import 'package:test/test.dart';

void main() {
  group('CensorBleepType.censored', () {
    group('with CensorType.full and CensorBleepType.asterisk', () {
      test('masks exact profanity with matching number of asterisks', () {
        final result = CensorBleepType.censored(
          word: 'badword',
          profanity: 'badword',
          bleep: CensorBleepType.asterisk,
          censorType: CensorType.full,
        );
        expect(result, equals('*******'));
      });

      test('masks profanity embedded inside a larger word', () {
        final result = CensorBleepType.censored(
          word: 'prefixbadwordsuffix',
          profanity: 'badword',
          bleep: CensorBleepType.asterisk,
          censorType: CensorType.full,
        );
        expect(result, equals('prefix*******suffix'));
      });

      test('masks multiple occurrences of profanity in the same word', () {
        final result = CensorBleepType.censored(
          word: 'badword_and_badword',
          profanity: 'badword',
          bleep: CensorBleepType.asterisk,
          censorType: CensorType.full,
        );
        expect(result, equals('*******_and_*******'));
      });

      test('returns original word if profanity is not found', () {
        final result = CensorBleepType.censored(
          word: 'cleanword',
          profanity: 'badword',
          bleep: CensorBleepType.asterisk,
          censorType: CensorType.full,
        );
        expect(result, equals('cleanword'));
      });

      test('returns original word when profanity is empty', () {
        expect(
          CensorBleepType.censored(
            word: 'badword',
            profanity: '',
            bleep: CensorBleepType.asterisk,
            censorType: CensorType.full,
          ),
          equals('badword'),
        );
        expect(
          CensorBleepType.censored(
            word: 'badword',
            profanity: '',
            bleep: CensorBleepType.asterisk,
            censorType: CensorType.firstLetter,
          ),
          equals('badword'),
        );
      });
    });

    group('with CensorType.firstLetter and CensorBleepType.asterisk', () {
      test('keeps first letter and masks the remainder with asterisks', () {
        final result = CensorBleepType.censored(
          word: 'badword',
          profanity: 'badword',
          bleep: CensorBleepType.asterisk,
          censorType: CensorType.firstLetter,
        );
        expect(result, equals('b******'));
      });

      test('masks embedded profanity while preserving first letter', () {
        final result = CensorBleepType.censored(
          word: 'superbadword',
          profanity: 'badword',
          bleep: CensorBleepType.asterisk,
          censorType: CensorType.firstLetter,
        );
        expect(result, equals('superb******'));
      });

      test('handles single-character profanity without error', () {
        final result = CensorBleepType.censored(
          word: 'x',
          profanity: 'x',
          bleep: CensorBleepType.asterisk,
          censorType: CensorType.firstLetter,
        );
        expect(result, equals('x'));
      });

      test('handles two-character profanity by retaining one letter and masking one', () {
        final result = CensorBleepType.censored(
          word: 'no',
          profanity: 'no',
          bleep: CensorBleepType.asterisk,
          censorType: CensorType.firstLetter,
        );
        expect(result, equals('n*'));
      });
    });

    group('with CensorBleepType.random', () {
      test('masks full word with random characters of identical length', () {
        const profanity = 'offensive';
        final result = CensorBleepType.censored(
          word: profanity,
          profanity: profanity,
          bleep: CensorBleepType.random,
          censorType: CensorType.full,
        );

        expect(result.length, equals(profanity.length));
        expect(result, isNot(equals(profanity)));
        expect(result, isNot(contains('*')));
        for (final codeUnit in result.codeUnits) {
          expect(codeUnit, inInclusiveRange(89, 121));
        }
      });

      test('retains first letter and randomizes the remainder', () {
        const profanity = 'offensive';
        final result = CensorBleepType.censored(
          word: profanity,
          profanity: profanity,
          bleep: CensorBleepType.random,
          censorType: CensorType.firstLetter,
        );

        expect(result.length, equals(profanity.length));
        expect(result[0], equals('o'));
        expect(result.substring(1), isNot(contains('*')));
        for (final codeUnit in result.substring(1).codeUnits) {
          expect(codeUnit, inInclusiveRange(89, 121));
        }
      });
    });

    group('Enum definitions', () {
      test('CensorType contains expected values', () {
        expect(
          CensorType.values,
          containsAll([CensorType.full, CensorType.firstLetter]),
        );
        expect(CensorType.values.length, equals(2));
      });

      test('CensorBleepType contains expected values', () {
        expect(
          CensorBleepType.values,
          containsAll([CensorBleepType.asterisk, CensorBleepType.random]),
        );
        expect(CensorBleepType.values.length, equals(2));
      });
    });
  });
}
