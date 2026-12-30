import '../censoring/censor_bleep_type.dart';
import '../censoring/censor_type.dart';
import '../dictionary/language.dart';

part 'profanity_masker.dart';
part 'profanity_normalizer.dart';
part 'profanity_pattern.dart';

/// Detects and censors profanity across configurable language dictionaries.
class Profanity({List<String> languages = const [Language.en]}) {
  /// Language codes used to build the profanity dictionary.
  ///
  /// Defaults to `[Language.en]`.
  final languages = List<String>.unmodifiable(languages);

  final _pattern = _buildPattern(languages);

  /// Creates a profanity filter for the configured [languages].
  this;

  /// Whether [text] contains any profanity term from the active dictionary.
  bool containsProfanity(String text) {
    if (text.isEmpty || _pattern == null) return false;
    return _pattern.hasMatch(_normalize(text));
  }

  /// Censors profanity occurrences in [text].
  ///
  /// Masking style can be customized with [bleepType] and [censorType].
  String censor(
    String text, {
    CensorBleepType bleepType = .asterisk,
    CensorType censorType = .full,
  }) {
    if (text.isEmpty || _pattern == null) return text;

    StringBuffer? buffer;
    var cursor = 0;

    for (final match in _pattern.allMatches(_normalize(text))) {
      buffer ??= StringBuffer();
      final maskStart = switch (censorType) {
        .full => match.start,
        .firstLetter =>
          match.start + _firstCodePointLength(text, match.start, match.end),
      };

      buffer.write(text.substring(cursor, maskStart));
      _writeMask(buffer, text, maskStart, match.end, bleepType);
      cursor = match.end;
    }

    if (buffer == null) return text;
    buffer.write(text.substring(cursor));
    return buffer.toString();
  }
}
