import 'package:dart_profanity/dart_profanity.dart';
import 'package:test/test.dart';

void main() {
  group('Language', () {
    test('defines all 8 supported language codes', () {
      expect(
        Language.codes,
        equals(const [
          Language.en,
          Language.de,
          Language.es,
          Language.fr,
          Language.it,
          Language.nl,
          Language.pt,
          Language.tr,
        ]),
      );
      expect(Language.codes.length, equals(8));
    });

    test('constants correspond to expected ISO-like language codes', () {
      expect(Language.en, equals('en'));
      expect(Language.de, equals('de'));
      expect(Language.es, equals('es'));
      expect(Language.fr, equals('fr'));
      expect(Language.it, equals('it'));
      expect(Language.nl, equals('nl'));
      expect(Language.pt, equals('pt'));
      expect(Language.tr, equals('tr'));
    });

    group('wordsFor', () {
      test('returns non-empty dictionary for all supported language codes', () {
        for (final code in Language.codes) {
          final words = Language.wordsFor(code);
          expect(
            words,
            isNotEmpty,
            reason: 'Language "$code" dictionary should not be empty.',
          );
        }
      });

      test('contains only non-empty, trimmed words in all dictionaries', () {
        for (final code in Language.codes) {
          final words = Language.wordsFor(code);
          for (final word in words) {
            expect(
              word.trim().isNotEmpty,
              isTrue,
              reason: 'Empty or whitespace word found in language "$code".',
            );
            expect(
              word,
              equals(word.trim()),
              reason:
                  'Word "$word" has untrimmed whitespace in language "$code".',
            );
          }
        }
      });

      test(
        'returns an empty list for unsupported or invalid language codes',
        () {
          expect(Language.wordsFor(''), isEmpty);
          expect(Language.wordsFor('xyz'), isEmpty);
          expect(Language.wordsFor('EN'), isEmpty);
          expect(Language.wordsFor('de_DE'), isEmpty);
        },
      );
    });
  });
}
