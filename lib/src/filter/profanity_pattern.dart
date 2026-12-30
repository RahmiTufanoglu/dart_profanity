part of 'profanity.dart';

final _regexSyntaxChars = RegExp(r'[\\^$.*+?()[\]{}|]');
final _shortAlphabetic = RegExp(r'^\p{L}{1,2}$', unicode: true);

RegExp? _buildPattern(List<String> languages) {
  final words = <String>{
    for (final code in languages.toSet())
      for (final word in Language.wordsFor(code))
        if (word.isNotEmpty) _normalize(word),
  }.toList()..sort((a, b) => b.length.compareTo(a.length));

  if (words.isEmpty) return null;
  return RegExp(words.map(_wordPattern).join('|'), unicode: true);
}

String _escapeUnicodePattern(String text) =>
    text.replaceAllMapped(_regexSyntaxChars, (m) => '\\${m[0]}');

String _wordPattern(String word) {
  final escaped = _escapeUnicodePattern(word);
  if (_shortAlphabetic.hasMatch(word)) {
    return '(?<![\\p{L}\\p{N}])$escaped(?![\\p{L}\\p{N}])';
  }
  return escaped;
}
