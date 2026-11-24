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

  /// Returns a censored version of [word] by replacing occurrences of [profanity].
  ///
  /// The [censorType] dictates whether the entire word or all characters after
  /// the first character are masked.
  static String censored({
    required String word,
    required String profanity,
    required CensorBleepType bleep,
    required CensorType censorType,
  }) {
    final (prefix, censoredLength) = switch (censorType) {
      .full => ('', profanity.length),
      .firstLetter => (profanity[0], profanity.length - 1),
    };

    final replacement = switch (bleep) {
      .random => String.fromCharCodes(
        List.generate(censoredLength, (_) => _random.nextInt(33) + 89),
      ),
      .asterisk => '*' * censoredLength,
    };

    return word.replaceAll(profanity, '$prefix$replacement');
  }
}
