import 'dart:math';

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

    final generator = random ?? _random;
    return switch (this) {
      .asterisk => '*' * length,
      .random => String.fromCharCodes(
        Iterable.generate(length, (_) => generator.nextInt(26) + 97),
      ),
    };
  }
}
