import 'censor_bleep_type.dart';
import 'dictionary/language.dart';

/// Detects and censors profanity across configurable language dictionaries.
class Profanity({List<String> languages = const [Language.en]}) {
  /// Language codes used to build the profanity dictionary.
  ///
  /// Defaults to `[Language.en]`.
  final List<String> languages = List<String>.unmodifiable(languages);

  final RegExp? _pattern = _buildPattern(languages);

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

  static RegExp? _buildPattern(List<String> languages) {
    final words = {
      for (final code in languages.toSet())
        for (final word in Language.wordsFor(code))
          if (word.isNotEmpty) _normalize(word),
    }.toList()..sort((a, b) => b.length.compareTo(a.length));

    if (words.isEmpty) return null;
    return RegExp(words.map(_wordPattern).join('|'), unicode: true);
  }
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
      continue;
    }
    buffer.write(switch (bleepType) {
      .asterisk => mask[i],
      .random =>
        original != original.toLowerCase() ? mask[i].toUpperCase() : mask[i],
    });
  }
}

int _firstCodePointLength(String text, int start, int end) =>
    start + 1 < end && (text.codeUnitAt(start) & 0xFC00) == 0xD800 ? 2 : 1;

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
