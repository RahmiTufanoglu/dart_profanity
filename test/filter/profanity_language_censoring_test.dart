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

  group('Profanity language-specific censoring', () {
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
  });
}
