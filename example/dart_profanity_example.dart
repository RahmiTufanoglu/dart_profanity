import 'package:dart_profanity/dart_profanity.dart';

void main() {
  final profanity = Profanity();
  final result = profanity.censor(
    'FuckYou assfuckerAsshole and pUSSy!',
    bleepType: .asterisk,
    censorType: .firstLetter,
  );
  print('result: $result');
}
