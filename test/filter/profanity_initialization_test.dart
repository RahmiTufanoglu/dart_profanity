import 'package:dart_profanity/dart_profanity.dart';
import 'package:test/test.dart';

void main() {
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
      final input = <String>[Language.en];
      final filter = Profanity(languages: input);
      input.add(Language.de);

      expect(filter.languages, equals(const [Language.en]));
      expect(filter.containsProfanity('arschloch'), isFalse);
      expect(() => filter.languages.add(Language.de), throwsUnsupportedError);
    });
  });
}
