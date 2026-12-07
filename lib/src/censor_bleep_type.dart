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
  String mask(int length) {
    if (length <= 0) return '';

    return switch (this) {
      .asterisk => '*' * length,
      .random => String.fromCharCodes(
        Iterable<int>.generate(length, (_) => _random.nextInt(33) + 89),
      ),
    };
  }
}
