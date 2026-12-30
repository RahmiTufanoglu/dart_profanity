import 'package:dart_profanity/dart_profanity.dart';
import 'package:test/test.dart';

void main() {
  final enFilter = Profanity();
  final deFilter = Profanity(languages: const [Language.de]);
  final trFilter = Profanity(languages: const [Language.tr]);

  group('Profanity censoring', () {
    test('handles edge case inputs like empty strings and whitespace', () {
      expect(enFilter.censor(''), equals(''));
      expect(enFilter.censor('   '), equals('   '));
      expect(enFilter.censor('\t'), equals('\t'));
    });

    test('returns clean sentences completely unmodified', () {
      const clean = 'This is a completely respectful and clean sentence.';
      expect(enFilter.censor(clean), equals(clean));
    });

    test('preserves multiple spaces between words', () {
      final result = enFilter.censor('fuck   bitch');
      expect(result, equals('****   *****'));
    });

    test('preserves surrounding punctuation and symbols around profanity', () {
      expect(enFilter.censor('Hello, fucker!'), equals('Hello, ******!'));
      expect(enFilter.censor('Is this "shit"?'), equals('Is this "****"?'));
      expect(
        enFilter.censor('(bitch) & [asshole]'),
        equals('(*****) & [*******]'),
      );
    });

    test(
      'censors full words with asterisks and preserves surrounding text',
      () {
        final result = enFilter.censor(
          'FuckYou fuckerAsshole and pUSSy!',
          bleepType: .asterisk,
          censorType: .full,
        );
        expect(result, equals('****You ************* and *****!'));
      },
    );

    test('prioritizes longer matches over shorter sub-matches (greedy)', () {
      expect(enFilter.censor('asshole', censorType: .full), equals('*******'));
      expect(
        enFilter.censor('asshole', censorType: .firstLetter),
        equals('a******'),
      );
      expect(
        enFilter.censor('Asshole', censorType: .firstLetter),
        equals('A******'),
      );
    });

    test(
      'retains first letter and preserves original casing when configured',
      () {
        expect(
          enFilter.censor('Asshole', censorType: .firstLetter),
          equals('A******'),
        );
        expect(
          enFilter.censor('FUCKER', censorType: .firstLetter),
          equals('F*****'),
        );
        expect(
          enFilter.censor('fucker', censorType: .firstLetter),
          equals('f*****'),
        );
        expect(
          trFilter.censor(
            'kırk orospu bir araya gelse senin gibi bir piç doğuramaz.',
            bleepType: .asterisk,
            censorType: .firstLetter,
          ),
          equals('kırk o***** bir araya gelse senin gibi bir p** doğuramaz.'),
        );
        expect(trFilter.censor('PİÇ', censorType: .firstLetter), equals('P**'));
      },
    );

    test('preserves all-caps casing on full censoring', () {
      expect(enFilter.censor('FUCKER', censorType: .full), equals('******'));
    });

    test('replaces profanity with random characters of matching length', () {
      const input = 'Arschloch';
      final result = deFilter.censor(input, bleepType: .random);

      expect(result, hasLength(input.length));
      expect(result, isNot(equals(input)));
      expect(result, isNot(equals('*********')));
    });

    test('preserves uppercase casing with random bleep type', () {
      const input = 'FUCKER';
      final result = enFilter.censor(input, bleepType: .random);

      expect(result, hasLength(input.length));
      expect(result, equals(result.toUpperCase()));
    });

    test('preserves lowercase and mixed casing with random bleep type', () {
      final lower = enFilter.censor('fucker', bleepType: .random);
      expect(lower, hasLength(6));
      expect(lower, equals(lower.toLowerCase()));

      const mixedInput = 'FuCkEr';
      final mixed = enFilter.censor(mixedInput, bleepType: .random);
      expect(mixed, hasLength(mixedInput.length));
      for (var i = 0; i < mixedInput.length; i++) {
        final expectedUpper = i.isEven;
        expect(
          mixed[i],
          equals(
            expectedUpper ? mixed[i].toUpperCase() : mixed[i].toLowerCase(),
          ),
        );
      }
    });

    test('censors multi-word phrases and preserves internal spaces', () {
      expect(
        enFilter.censor('alabama hot pocket'),
        equals('******* *** ******'),
      );
      expect(
        enFilter.censor('Alabama hot pocket', censorType: .firstLetter),
        equals('A****** *** ******'),
      );
      expect(enFilter.censor('ass clown'), equals('*** *****'));
      expect(deFilter.censor('Fresse halten!'), equals('****** ******!'));
      expect(
        trFilter.censor('allah belanı versin'),
        equals('***** ****** ******'),
      );

      final randomPhrase = enFilter.censor(
        'alabama hot pocket',
        bleepType: .random,
      );
      expect(randomPhrase, hasLength(18));
      expect(randomPhrase[7], equals(' '));
      expect(randomPhrase[11], equals(' '));
      expect(randomPhrase, isNot(equals('alabama hot pocket')));
    });

    test('censors multiple occurrences within the same token', () {
      expect(enFilter.censor('fuck_and_fuck'), equals('****_and_****'));
      expect(
        enFilter.censor('fuck_and_fuck', censorType: .firstLetter),
        equals('f***_and_f***'),
      );
    });

    test('handles surrogate-pair profanity without splitting UTF-16 pairs', () {
      expect(enFilter.censor('🖕', censorType: .full), equals('**'));
      expect(enFilter.censor('🖕', censorType: .firstLetter), equals('🖕'));
      expect(
        enFilter.censor('🖕bitch', censorType: .firstLetter),
        equals('🖕b****'),
      );
    });
  });
}
