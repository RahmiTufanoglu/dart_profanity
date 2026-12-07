import 'package:dart_profanity/dart_profanity.dart';
import 'package:test/test.dart';

void main() {
  final enFilter = Profanity();
  final deFilter = Profanity(languages: const [Language.de]);
  final trFilter = Profanity(languages: const [Language.tr]);
  final esFilter = Profanity(languages: const [Language.es]);
  final frFilter = Profanity(languages: const [Language.fr]);
  final itFilter = Profanity(languages: const [Language.it]);
  final ptFilter = Profanity(languages: const [Language.pt]);
  final nlFilter = Profanity(languages: const [Language.nl]);

  group('Profanity initialization and configuration', () {
    test(
      'defaults to English dictionary when no language list is specified',
      () {
        final defaultFilter = Profanity();
        expect(defaultFilter.containsProfanity('bitch'), isTrue);
        expect(defaultFilter.containsProfanity('arschloch'), isFalse);
      },
    );

    test(
      'initializes cleanly with empty language list and detects nothing',
      () {
        final emptyFilter = Profanity(languages: const []);
        expect(emptyFilter.containsProfanity('fuck'), isFalse);
        expect(emptyFilter.censor('fuck this'), equals('fuck this'));
      },
    );

    test(
      'handles duplicate languages gracefully without corrupted censoring',
      () {
        final duplicateFilter = Profanity(
          languages: const [Language.en, Language.en],
        );
        expect(duplicateFilter.containsProfanity('fuck'), isTrue);
        expect(duplicateFilter.censor('fuck'), equals('****'));
      },
    );

    test('handles unsupported language codes gracefully', () {
      final unknownFilter = Profanity(
        languages: const ['unsupported_xyz', 'unknown_lang'],
      );
      expect(unknownFilter.containsProfanity('fuck'), isFalse);
      expect(unknownFilter.censor('clean text'), equals('clean text'));
    });

    test('defensively copies and exposes unmodifiable languages list', () {
      final input = [Language.en];
      final filter = Profanity(languages: input);
      input.add(Language.de);

      expect(filter.languages, equals(const [Language.en]));
      expect(filter.containsProfanity('arschloch'), isFalse);
      expect(() => filter.languages.add(Language.de), throwsUnsupportedError);
    });
  });

  group('Profanity detection', () {
    test('detects profanity case-insensitively and ignores clean text', () {
      expect(
        enFilter.containsProfanity('You are an aSShole & FuCKer.'),
        isTrue,
      );
      expect(enFilter.containsProfanity('Hello friendly world!'), isFalse);
    });

    test(
      'returns false for empty string, blank whitespace, and punctuation',
      () {
        expect(enFilter.containsProfanity(''), isFalse);
        expect(enFilter.containsProfanity('   '), isFalse);
        expect(enFilter.containsProfanity('\t\n'), isFalse);
        expect(enFilter.containsProfanity('!@#\$%^&*()-_=+'), isFalse);
      },
    );

    test(
      'detects embedded profanities within substrings and alphanumeric tokens',
      () {
        expect(enFilter.containsProfanity('whatthefuckisthis'), isTrue);
        expect(enFilter.containsProfanity('user_asshole_99'), isTrue);
        expect(enFilter.containsProfanity('superbitch'), isTrue);
      },
    );

    test('isolates configured language dictionaries', () {
      expect(deFilter.containsProfanity('Du bist ein Arschloch!'), isTrue);
      expect(deFilter.containsProfanity('bitch'), isFalse);
      expect(trFilter.containsProfanity('amk senin!'), isTrue);
      expect(esFilter.containsProfanity('Eres un pendejo'), isTrue);
      expect(esFilter.containsProfanity('salope'), isFalse);
      expect(frFilter.containsProfanity('C est une salope'), isTrue);
      expect(frFilter.containsProfanity('stronzo'), isFalse);
      expect(itFilter.containsProfanity('Che cazzo fai'), isTrue);
      expect(itFilter.containsProfanity('klootzak'), isFalse);
      expect(ptFilter.containsProfanity('Que caralho'), isTrue);
      expect(ptFilter.containsProfanity('arschloch'), isFalse);
      expect(nlFilter.containsProfanity('Wat een klootzak'), isTrue);
      expect(nlFilter.containsProfanity('pendejo'), isFalse);
    });

    test('detects multi-language filter combinations', () {
      final multiFilter = Profanity(
        languages: const [Language.en, Language.de, Language.es, Language.fr],
      );

      expect(multiFilter.containsProfanity('fucker'), isTrue);
      expect(multiFilter.containsProfanity('arschloch'), isTrue);
      expect(multiFilter.containsProfanity('mierda'), isTrue);
      expect(multiFilter.containsProfanity('merde'), isTrue);
      expect(multiFilter.containsProfanity('hello world'), isFalse);
    });

    test(
      'normalizes Turkish special characters in uppercase and lowercase',
      () {
        expect(trFilter.containsProfanity('sıkık'), isTrue);
        expect(trFilter.containsProfanity('SIKIK'), isTrue);
        expect(trFilter.containsProfanity('piç'), isTrue);
        expect(trFilter.containsProfanity('PİÇ'), isTrue);
        expect(trFilter.containsProfanity('orospuçocuğu'), isTrue);
        expect(trFilter.containsProfanity('temiz bir selam'), isFalse);
      },
    );
  });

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

    test('normalizes Turkish special characters during censoring', () {
      final result = trFilter.censor(
        'göt amına tantuni sokuyum',
        bleepType: .asterisk,
      );
      expect(result, equals('*** ***** tantuni sokuyum'));
    });

    test('preserves non-profane Turkish diacritics within censored tokens', () {
      expect(trFilter.censor('kırkpiç'), equals('kırk***'));
    });

    test('censors German profanity with full and firstLetter modes', () {
      expect(
        deFilter.censor(
          'Du blödes Arschloch!',
          bleepType: .asterisk,
          censorType: .firstLetter,
        ),
        equals('Du blödes A********!'),
      );
      expect(
        deFilter.censor(
          'Du blödes Arschloch!',
          bleepType: .asterisk,
          censorType: .full,
        ),
        equals('Du blödes *********!'),
      );
    });

    test('censors Spanish profanity', () {
      expect(
        esFilter.censor(
          'Vete a la mierda cabron',
          bleepType: .asterisk,
          censorType: .firstLetter,
        ),
        equals('V*** * ** ****** c*****'),
      );
      expect(
        esFilter.censor(
          'Eres un pendejo y cabron',
          bleepType: .asterisk,
          censorType: .firstLetter,
        ),
        equals('Eres un p****** y c*****'),
      );
    });

    test('censors French profanity', () {
      final result = frFilter.censor(
        'Putain c est de la merde',
        bleepType: .asterisk,
        censorType: .full,
      );
      expect(result, equals('****** c est de la *****'));
    });

    test('censors Italian profanity', () {
      final result = itFilter.censor(
        'Che cazzo fai stronzo',
        bleepType: .asterisk,
        censorType: .firstLetter,
      );
      expect(result, equals('Che c**** fai s******'));
    });

    test('censors Portuguese profanity', () {
      final result = ptFilter.censor(
        'Que caralho seu viado',
        bleepType: .asterisk,
        censorType: .full,
      );
      expect(result, equals('Que ******* seu *****'));
    });

    test('censors Dutch profanity', () {
      final result = nlFilter.censor(
        'Wat een klootzak en eikel',
        bleepType: .asterisk,
        censorType: .firstLetter,
      );
      expect(result, equals('Wat een k******* en e****'));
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

    test('applies word boundaries to short 2-letter terms', () {
      expect(trFilter.containsProfanity('kitap'), isFalse);
      expect(trFilter.containsProfanity('gitmek'), isFalse);
      expect(trFilter.containsProfanity('koca'), isFalse);
      expect(trFilter.containsProfanity('hoca'), isFalse);
      expect(trFilter.containsProfanity('koç'), isFalse);
      expect(
        trFilter.censor('kitap gitmek koca hoca koç'),
        equals('kitap gitmek koca hoca koç'),
      );

      expect(ptFilter.containsProfanity('cultura'), isFalse);
      expect(ptFilter.containsProfanity('cuidado'), isFalse);
      expect(ptFilter.containsProfanity('documento'), isFalse);
      expect(ptFilter.censor('cultura cuidado'), equals('cultura cuidado'));

      expect(enFilter.containsProfanity('exxon'), isFalse);

      expect(trFilter.containsProfanity('sen bir it!'), isTrue);
      expect(trFilter.censor('sen bir it!'), equals('sen bir **!'));
      expect(trFilter.censor('OÇ'), equals('**'));
      expect(ptFilter.censor('seu cu!'), equals('seu **!'));
      expect(enFilter.censor('xx'), equals('**'));
    });

    test('censors multiple occurrences within the same token', () {
      expect(enFilter.censor('fuck_and_fuck'), equals('****_and_****'));
      expect(
        enFilter.censor('fuck_and_fuck', censorType: .firstLetter),
        equals('f***_and_f***'),
      );
    });

    test('supports all languages combined in a single instance', () {
      final allFilter = Profanity(languages: Language.codes);
      expect(allFilter.containsProfanity('fucker'), isTrue);
      expect(allFilter.containsProfanity('arschloch'), isTrue);
      expect(allFilter.containsProfanity('orospu'), isTrue);
      expect(
        allFilter.censor('fucker arschloch mierda putain cazzo caralho eikel'),
        equals('****** ********* ****** ****** ***** ******* *****'),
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
