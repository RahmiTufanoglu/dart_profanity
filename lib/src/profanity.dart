import 'censor_bleep_type.dart';
import 'dictionary/language.dart';

/// Detects and censors profanity across configurable language dictionaries.
class Profanity({
  /// Language codes used to build the profanity dictionary.
  ///
  /// Defaults to `[Language.en]`.
  final List<String> languages = const [Language.en],
}) {
  final RegExp? _pattern = _buildPattern(languages);

  /// Whether [text] contains any profanity term from the active dictionary.
  bool containsProfanity(String text) {
    final pattern = _pattern;
    if (text.isEmpty || pattern == null) return false;
    return pattern.hasMatch(_normalize(text));
  }

  /// Censors profanity occurrences in [text].
  ///
  /// Masking style can be customized with [bleepType] and [censorType].
  String censor(
    String text, {
    CensorBleepType bleepType = .asterisk,
    CensorType censorType = .full,
  }) {
    final pattern = _pattern;
    if (text.isEmpty || pattern == null) return text;
    return text
        .split(' ')
        .map((word) => _censorWord(word, pattern, bleepType, censorType))
        .join(' ');
  }

  static RegExp? _buildPattern(List<String> languages) {
    final words =
        {
            for (final code in languages.toSet())
              for (final word in Language.wordsFor(code))
                if (word.isNotEmpty) _normalize(word),
          }.where((word) => word.isNotEmpty).toList()
          ..sort((a, b) => b.length.compareTo(a.length));

    if (words.isEmpty) return null;
    return RegExp(words.map(RegExp.escape).join('|'));
  }

  String _censorWord(
    String word,
    RegExp pattern,
    CensorBleepType bleepType,
    CensorType censorType,
  ) {
    if (word.isEmpty) return word;

    StringBuffer? buffer;
    var cursor = 0;

    for (final match in pattern.allMatches(_normalize(word))) {
      buffer ??= StringBuffer();
      buffer.write(word.substring(cursor, match.start));

      final maskStart = switch (censorType) {
        .full => match.start,
        .firstLetter =>
          match.start +
              (match.start + 1 < match.end &&
                      (word.codeUnitAt(match.start) & 0xFC00) == 0xD800
                  ? 2
                  : 1),
      };
      if (maskStart > match.start) {
        buffer.write(word.substring(match.start, maskStart));
      }

      final mask = bleepType.mask(match.end - maskStart);
      if (bleepType == .random) {
        for (var i = 0; i < mask.length; i++) {
          final original = word[maskStart + i];
          buffer.write(
            original != original.toLowerCase()
                ? mask[i].toUpperCase()
                : mask[i],
          );
        }
      } else {
        buffer.write(mask);
      }

      cursor = match.end;
    }

    if (buffer == null) return word;
    buffer.write(word.substring(cursor));
    return buffer.toString();
  }
}

String _normalize(String text) => text
    .replaceAll('İ', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i')
    .replaceAll('ș', 's')
    .replaceAll('ş', 's')
    .replaceAll('ç', 'c');
