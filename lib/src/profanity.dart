import 'censor_bleep_type.dart';
import 'dictionary/language.dart';

/// Detects and censors profanity across configurable language dictionaries.
class Profanity({List<String> languages = const [Language.en]}) {
  /// Language codes used to build the profanity dictionary.
  ///
  /// Defaults to `[Language.en]`.
  final List<String> languages;

  final RegExp? _pattern;

  /// Creates a profanity filter for the configured [languages].
  this
    : languages = List<String>.unmodifiable(languages),
      _pattern = _buildPattern(languages);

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

    StringBuffer? buffer;
    var cursor = 0;

    for (final match in pattern.allMatches(_normalize(text))) {
      buffer ??= StringBuffer();
      buffer.write(text.substring(cursor, match.start));

      final maskStart = switch (censorType) {
        .full => match.start,
        .firstLetter =>
          match.start +
              (match.start + 1 < match.end &&
                      (text.codeUnitAt(match.start) & 0xFC00) == 0xD800
                  ? 2
                  : 1),
      };
      if (maskStart > match.start) {
        buffer.write(text.substring(match.start, maskStart));
      }

      _writeMask(buffer, text, maskStart, match.end, bleepType);
      cursor = match.end;
    }

    if (buffer == null) return text;
    buffer.write(text.substring(cursor));
    return buffer.toString();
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
    return RegExp(words.map(_wordPattern).join('|'), unicode: true);
  }

  void _writeMask(
    StringBuffer buffer,
    String text,
    int start,
    int end,
    CensorBleepType bleepType,
  ) {
    final length = end - start;
    if (length <= 0) return;

    final mask = bleepType.mask(length);
    for (var i = 0; i < length; i++) {
      final original = text[start + i];
      if (original == ' ') {
        buffer.write(' ');
      } else if (bleepType == .random) {
        buffer.write(
          original != original.toLowerCase() ? mask[i].toUpperCase() : mask[i],
        );
      } else {
        buffer.write(mask[i]);
      }
    }
  }
}

final _regexSyntaxChars = RegExp(r'[\\^$.*+?()[\]{}|]');
final _shortAlphabetic = RegExp(r'^\p{L}{1,2}$', unicode: true);

String _escapeUnicodePattern(String text) =>
    text.replaceAllMapped(_regexSyntaxChars, (m) => '\\${m[0]}');

String _wordPattern(String word) {
  final escaped = _escapeUnicodePattern(word);
  if (_shortAlphabetic.hasMatch(word)) {
    return '(?<![\\p{L}\\p{N}])$escaped(?![\\p{L}\\p{N}])';
  }
  return escaped;
}

String _normalize(String text) => text
    .replaceAll('İ', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i')
    .replaceAll('ș', 's')
    .replaceAll('ş', 's')
    .replaceAll('ç', 'c');
