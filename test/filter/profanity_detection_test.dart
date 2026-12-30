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
}
