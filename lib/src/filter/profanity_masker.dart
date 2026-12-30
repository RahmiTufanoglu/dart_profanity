part of 'profanity.dart';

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
