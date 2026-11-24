<!-- 
A profanity filter written in Dart.
⚠️️ Still in progress and not ready to use. ⚠️️
-->

This package censors profanity in String sequences and delivers some censor options for your needs.

## Experimental 🚧
Dart Profanity is an experimental project under development and should not be used in production at this time.

## Features

- Censors profanity for multiple languages:
  - English (`en`)
  - German (`de`)
  - Spanish (`es`)
  - French (`fr`)
  - Italian (`it`)
  - Dutch (`nl`)
  - Portuguese (`pt`)
  - Turkish (`tr`)
- Masking options: full censor or preserve the first letter
- Replacement styles: asterisks (`*`) or random characters
- Multi-language support in a single filter instance
- Simple API with no overhead
- Zero third-party dependencies
- Open for everyone
- Contributions are welcome :)

## Getting started

Enter in the console:

```bash
dart pub add dart_profanity
```

## Usage

```dart
import 'package:dart_profanity/dart_profanity.dart';

void main() {
  // Single or multiple languages (defaults to [Language.en])
  final profanity = Profanity(languages: [Language.en, Language.de, Language.es]);

  final isProfanity = profanity.containsProfanity('YoU aRe aN aSShole & FuCKer.');
  print(isProfanity); // Outputs: true

  // Censor with asterisks (full masking)
  final censored = profanity.censor(
    'Asshole',
    bleepType: .asterisk,
    censorType: .full,
  );
  print(censored); // Outputs: *******

  // Censor retaining the first letter
  final firstLetterCensored = profanity.censor(
    'Asshole',
    bleepType: .asterisk,
    censorType: .firstLetter,
  );
  print(firstLetterCensored); // Outputs: A******
}
```

## Additional information

GitHub: https://github.com/RahmiTufanoglu/dart_profanity
