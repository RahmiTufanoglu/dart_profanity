## 2.0.0 - 2026-12-07

- **Breaking:** Upgraded minimum Dart SDK constraint to `^3.13.0` and
  modernized the API with primary constructors, dot shorthands, and `Language`
  constants (`Language.en`, `Language.de`, `Language.es`, `Language.fr`,
  `Language.it`, `Language.nl`, `Language.pt`, `Language.tr`, `Language.codes`,
  `Language.wordsFor`).
- Added built-in dictionaries for 8 languages (`en`, `de`, `es`, `fr`, `it`,
  `nl`, `pt`, `tr`) and multi-language filtering in a single `Profanity`
  instance.
- Redesigned `Profanity` to compile a single longest-match-first Unicode
  `RegExp` once in the constructor and expose `languages` as an unmodifiable list.
- Fixed multi-word phrase censoring so phrases containing spaces are masked
  while preserving internal spaces and original casing.
- Added word-boundary matching for short (1–2 letter) alphabetic terms to reduce
  false positives in common clean words.
- Fixed `CensorBleepType.random` to generate lowercase ASCII letters (`a`–`z`)
  with case preservation and an optional `Random? random` parameter for testing.
- Added UTF-16 surrogate pair safety for emojis and normalized Turkish
  characters (`İ`/`ı`, `ş`/`ș`, `ç`).
- Enabled strict analyzer checks (`strict-casts`, `strict-inference`,
  `strict-raw-types`, `public_member_api_docs`, `lines_longer_than_80_chars`),
  updated CI workflows, and added release tooling.

## 1.1.0

- Added support for new languages: Spanish (`es`), French (`fr`), Italian (`it`), Portuguese (`pt`), and Dutch (`nl`).
- Significantly expanded and refined the profanity lists for English (`en`), German (`de`), and Turkish (`tr`).
- Improved dictionary matching and Turkish character normalization (`ş`/`ș`, `ı`/`i`, `ç`/`c`).
- Added comprehensive unit tests for all supported languages and multi-language combinations.

## 1.0.1

- Updating project information
- Updating README.md

## 1.0.0

- Initial version.
- Censors profanity in words for the languages english, german and turkish.
- You can enable the first letter and censor the rest.
