# dart_profanity

A lightweight, zero-dependency Dart package for detecting and censoring
profanity across multiple languages.

[![pub package](https://img.shields.io/pub/v/dart_profanity.svg)](https://pub.dev/packages/dart_profanity)
[![pub points](https://img.shields.io/pub/points/dart_profanity)](https://pub.dev/packages/dart_profanity/score)
[![Dart SDK](https://img.shields.io/badge/Dart-%3E%3D3.13.0-blue.svg)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/license-MIT-purple.svg)](https://github.com/RahmiTufanoglu/dart_profanity/blob/main/LICENSE)

## Features

- **Multi-language support** — Built-in dictionaries for 8 languages, usable
  individually or combined in a single filter instance.
- **Flexible masking modes** — Censor entire words (`CensorType.full`) or
  preserve the first letter (`CensorType.firstLetter`).
- **Customizable replacement styles** — Mask matches with asterisks
  (`CensorBleepType.asterisk`) or case-preserving pseudo-random letters
  (`CensorBleepType.random`).
- **Smart matching & normalization** — Case-insensitive, longest-match-first
  replacement, embedded substring detection, short-term word boundaries, UTF-16
  surrogate pair safety (emojis), and special-character normalization (e.g.,
  Turkish `İ`/`ı`, `ş`/`ș`, `ç`).
- **Preserves formatting** — Keeps surrounding punctuation, whitespace, and
  original casing intact.
- **Zero dependencies** — Pure Dart; works seamlessly in Flutter (iOS, Android,
  Web, Desktop), Dart CLI, and server-side apps.

## Supported Languages

| Language   | Code | Constant      |
| ---------- | ---- | ------------- |
| English    | `en` | `Language.en` |
| German     | `de` | `Language.de` |
| Spanish    | `es` | `Language.es` |
| French     | `fr` | `Language.fr` |
| Italian    | `it` | `Language.it` |
| Dutch      | `nl` | `Language.nl` |
| Portuguese | `pt` | `Language.pt` |
| Turkish    | `tr` | `Language.tr` |

Use `Language.codes` to enable all supported languages at once, or
`Language.wordsFor(code)` to inspect a dictionary directly.

## Installation

> Requires **Dart SDK `^3.13.0`**.

Using the Dart CLI:

```bash
dart pub add dart_profanity
```

Using the Flutter CLI:

```bash
flutter pub add dart_profanity
```

Or add it manually to your `pubspec.yaml`:

```yaml
dependencies:
  dart_profanity: ^2.0.0
```

## Quick Start

```dart
import 'package:dart_profanity/dart_profanity.dart';

void main() {
  // Defaults to English ([Language.en])
  final filter = Profanity();

  print(filter.containsProfanity('You are an aSShole & FuCKer.')); // true
  print(filter.containsProfanity('Hello friendly world!')); // false

  print(filter.censor('Hello, fucker!')); // Hello, ******!
  print(
    filter.censor('You are an Asshole.', censorType: .firstLetter),
  ); // You are an A******.
}
```

> The examples use Dart dot shorthands (e.g., `.firstLetter`, `.asterisk`,
> `.random`) for `CensorType` and `CensorBleepType`. Explicit enum values such
> as `CensorType.firstLetter` work identically.

## Examples

### Masking & Bleep Styles

```dart
import 'package:dart_profanity/dart_profanity.dart';

void main() {
  final filter = Profanity();

  // Full word masking with asterisks (default)
  print(filter.censor('Asshole'));
  // *******

  // Keep the first letter (preserves original casing)
  print(filter.censor('Asshole', censorType: .firstLetter));
  // A******

  // Replace with pseudo-random letters (preserves uppercase/lowercase)
  print(filter.censor('FUCKER', bleepType: .random));
  // e.g. KQPYWD (same length, uppercase preserved)

  // Combine first-letter retention with random letters
  print(filter.censor('Asshole', bleepType: .random, censorType: .firstLetter));
  // e.g. Akmbypr
}
```

### Multi-Language & All-Languages Filtering

```dart
import 'package:dart_profanity/dart_profanity.dart';

void main() {
  // Single non-English language (German)
  final deFilter = Profanity(languages: const [Language.de]);
  print(deFilter.censor('Du blödes Arschloch!', censorType: .firstLetter));
  // Du blödes A********!

  // Combine specific languages in a single filter instance
  final euFilter = Profanity(
    languages: const [Language.en, Language.de, Language.es, Language.fr],
  );
  print(euFilter.containsProfanity('mierda')); // true
  print(euFilter.containsProfanity('merde')); // true

  // Enable all 8 supported languages at once
  final allLanguagesFilter = Profanity(languages: Language.codes);
  print(
    allLanguagesFilter.censor(
      'fucker arschloch mierda putain cazzo caralho eikel',
    ),
  );
  // ****** ********* ****** ****** ***** ******* *****
}
```

### Substrings, Punctuation, Diacritics & Emojis

```dart
import 'package:dart_profanity/dart_profanity.dart';

void main() {
  final enFilter = Profanity();

  // Detects embedded profanity inside compound tokens & preserves punctuation
  print(enFilter.censor('FuckYou fuckerAsshole and pUSSy!'));
  // ****You ************* and *****!
  print(enFilter.censor('fuck_and_fuck', censorType: .firstLetter));
  // f***_and_f***

  // Handles UTF-16 surrogate pairs (emojis) safely
  print(enFilter.censor('🖕bitch', censorType: .firstLetter));
  // 🖕b****

  // Normalizes Turkish special characters & casing (İ/ı, ş/ș, ç)
  final trFilter = Profanity(languages: const [Language.tr]);
  print(trFilter.containsProfanity('PİÇ')); // true
  print(trFilter.censor('PİÇ', censorType: .firstLetter)); // P**
}
```

### Real-World Example: Chat Moderation & Form Validation

Reuse a single `Profanity` instance rather than recreating it on every call,
because the underlying regular expression is compiled once in the constructor:

```dart
import 'package:dart_profanity/dart_profanity.dart';

/// Moderates user-generated messages and form inputs.
class MessageModerator {
  MessageModerator({List<String> languages = const [Language.en]})
      : _filter = Profanity(languages: languages);

  final Profanity _filter;

  /// Returns a sanitized message with profanity partially masked.
  String sanitize(String message) =>
      _filter.censor(message, censorType: .firstLetter);

  /// Validator compatible with Flutter's `TextFormField.validator`.
  String? validateInput(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (_filter.containsProfanity(value)) {
      return 'Please avoid using inappropriate language.';
    }
    return null;
  }
}
```

## API Reference

### `Profanity`

| Member | Description |
| --- | --- |
| `Profanity({List<String> languages = const [Language.en]})` | Creates a filter configured with the given language codes. Defaults to English (`[Language.en]`). |
| `bool containsProfanity(String text)` | Returns `true` if `text` contains any term from the active dictionaries; returns `false` for empty input or when no valid languages are configured. |
| `String censor(String text, {CensorBleepType bleepType = .asterisk, CensorType censorType = .full})` | Returns `text` with all detected profanity masked according to `bleepType` and `censorType`. |

### `CensorType`

| Value | Behavior |
| --- | --- |
| `CensorType.full` | Replaces the entire matched profanity term (default). |
| `CensorType.firstLetter` | Preserves the first character (or full UTF-16 surrogate pair) and masks the remainder. |

### `CensorBleepType`

| Value | Behavior |
| --- | --- |
| `CensorBleepType.asterisk` | Replaces masked characters with `*` (default). |
| `CensorBleepType.random` | Replaces masked characters with pseudo-random ASCII characters while preserving original casing. |

`CensorBleepType` also exposes `String mask(int length, {Random? random})` to
generate a standalone replacement mask of a given length.

### `Language`

| Member | Description |
| --- | --- |
| `Language.en`, `de`, `es`, `fr`, `it`, `nl`, `pt`, `tr` | Supported ISO language code constants. |
| `Language.codes` | Immutable list containing all 8 supported language codes. |
| `Language.wordsFor(String languageCode)` | Returns the profanity word list for `languageCode`, or an empty list if unsupported. |

## Best Practices & Behavior Notes

- **Reuse instances:** Constructing `Profanity` deduplicates words and compiles
  a combined `RegExp`. Create one instance per language configuration (e.g., as
  a field or dependency-injected service) and reuse it.
- **Longest-match-first substring matching:** Words are sorted by length
  descending before matching so longer terms take precedence over shorter
  substrings (e.g., `asshole` is censored as a single 7-character match rather
  than `ass` + `hole`).
- **Graceful handling of edge cases:** Passing an empty `languages` list,
  duplicate language codes, or unrecognized language codes will not throw —
  unsupported codes are ignored and an empty active dictionary simply leaves
  text unmodified.

## Contributing

Contributions are welcome! Whether you want to expand existing dictionaries,
add a new language, report false positives/negatives, or improve matching
behavior:

1. Fork the [repository](https://github.com/RahmiTufanoglu/dart_profanity).
2. Create a feature branch (`git checkout -b feat/your-change`).
3. Run formatting, static analysis, and tests before opening a PR:
   ```bash
   dart format .
   dart analyze
   dart test
   ```
4. Open a pull request or file an issue on the
   [issue tracker](https://github.com/RahmiTufanoglu/dart_profanity/issues).

## License

This project is licensed under the MIT License — see the
[LICENSE](https://github.com/RahmiTufanoglu/dart_profanity/blob/main/LICENSE)
file for details.
