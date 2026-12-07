import 'dart:math';

/// Defines how profanity words should be masked.
enum CensorType {
  /// Censoring replaces the entire profanity word.
  full,

  /// Censoring keeps the first letter and masks the remainder of the word.
  firstLetter,
}

/// Available replacement strategies for censoring profanity.
enum CensorBleepType {
  /// Replaces characters with asterisks (`*`).
  asterisk,

  /// Replaces characters with pseudo-random characters.
  random;

  static final _random = Random();

  /// Returns a replacement mask of [length] characters using this strategy.
  ///
  /// When this is [CensorBleepType.random], an optional [random] generator can
  /// be provided for deterministic output.
  String mask(int length, {Random? random}) {
    if (length <= 0) return '';

    return switch (this) {
      .asterisk => '*' * length,
      .random => String.fromCharCodes(
        Iterable<int>.generate(
          length,
          (_) => (random ?? _random).nextInt(26) + 97,
        ),
      ),
    };
  }
}
