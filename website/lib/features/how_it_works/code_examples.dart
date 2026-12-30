class const CodeExample({
  required final String step,
  required final String title,
  required final String description,
  required final String snippet,
});

const codeExamples = <CodeExample>[
  CodeExample(
    step: '1',
    title: 'Create a filter once',
    description: 'Pick English by default, combine selected languages, or enable all 8 dictionaries at once.',
    snippet: r'''import 'package:dart_profanity/dart_profanity.dart';

// Defaults to English ([Language.en])
final filter = Profanity();

// Combine specific languages in one filter
final euFilter = Profanity(
  languages: const [Language.en, Language.de, Language.fr, Language.es],
);

// Or enable all 8 built-in dictionaries at once
final globalFilter = Profanity(languages: Language.codes);''',
  ),
  CodeExample(
    step: '2',
    title: 'Detect or censor anywhere',
    description: 'Check strings in validators or mask profanity while keeping punctuation, emojis, and casing intact.',
    snippet: r'''// Boolean check (case-insensitive, substring-aware)
filter.containsProfanity('You are an aSShole.'); // true
filter.containsProfanity('Hello friendly world!'); // false

// Full asterisk masking (default)
filter.censor('Hello, fucker!');
// -> Hello, ******!

// Keep first character (UTF-16 emoji surrogate-pair safe)
filter.censor('🖕bitch', censorType: .firstLetter);
// -> 🖕b****

// Pseudo-random replacement preserving uppercase/lowercase
filter.censor('FUCKER', bleepType: .random);
// -> e.g. KQPYMD''',
  ),
];
