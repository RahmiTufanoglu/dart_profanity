import 'dart:math';

import '../censoring/censor_bleep_type.dart';
import '../censoring/censor_type.dart';
import '../dictionary/language.dart';

final _regexSyntaxChars = RegExp(r'[\\^$.*+?()[\]{}|]');
final _shortAlphabetic = RegExp(r'^\p{L}{1,2}$', unicode: true);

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
  bool containsProfanity(String text) =>
      _pattern != null &&
      text.isNotEmpty &&
      _pattern.hasMatch(_normalize(text));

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

RegExp? _buildPattern(List<String> languages) {
  final words = <String>{
    for (final code in languages.toSet())
      for (final word in Language.wordsFor(code))
        if (word.isNotEmpty) _normalize(word),
  }.toList()..sort((a, b) => b.length.compareTo(a.length));

  if (words.isEmpty) return null;
  return RegExp(words.map(_wordPattern).join('|'), unicode: true);
}

String _wordPattern(String word) {
  final escaped = word.replaceAllMapped(_regexSyntaxChars, (m) => '\\${m[0]}');
  return _shortAlphabetic.hasMatch(word)
      ? '(?<![\\p{L}\\p{N}])$escaped(?![\\p{L}\\p{N}])'
      : escaped;
}

String _normalize(String text) => text
    .replaceAll('İ', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i')
    .replaceAll('ș', 's')
    .replaceAll('ş', 's')
    .replaceAll('ç', 'c');

void _writeMask(
  StringBuffer buffer,
  String text,
  int start,
  int end,
  CensorBleepType bleepType,
) {
  if (end <= start) return;

  switch (bleepType) {
    case .asterisk:
      for (var i = start; i < end; i++) {
        buffer.write(text[i] == ' ' ? ' ' : '*');
      }
    case .random:
      final mask = bleepType.mask(end - start);
      for (var i = 0; i < mask.length; i++) {
        final original = text[start + i];
        if (original == ' ') {
          buffer.write(' ');
        } else {
          final char = mask[i];
          buffer.write(
            original != original.toLowerCase() ? char.toUpperCase() : char,
          );
        }
      }
  }
}

int _firstCodePointLength(String text, int start, int end) =>
    String.fromCharCode(text.substring(start, min(start + 2, end)).runes.first)
        .length;
