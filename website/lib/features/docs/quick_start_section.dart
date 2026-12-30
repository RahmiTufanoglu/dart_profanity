import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_callout.dart';
import '../../shared/docs_code_block.dart';

class const QuickStartSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'quick-start',
    classes: 'docs-section',
    attributes: {'aria-labelledby': 'quick-start-title'},
    [
      h2(id: 'quick-start-title', [
        .text('Quick Start'),
        a(href: '#quick-start', classes: 'heading-anchor', attributes: {'aria-label': 'Link to Quick Start'}, [
          .text('#'),
        ]),
      ]),
      p([
        .text('Instantiate '),
        code([.text('Profanity')]),
        .text(' with one or more language codes. Passing no arguments defaults to English ('),
        code([.text('Language.en')]),
        .text(').'),
      ]),
      DocsCodeBlock(
        title: 'Create a filter',
        language: 'dart',
        codeText: r'''import 'package:dart_profanity/dart_profanity.dart';

// Defaults to English ([Language.en])
final filter = Profanity();

// Combine specific languages in one filter
final euFilter = Profanity(
  languages: const [Language.en, Language.de, Language.fr, Language.es],
);

// Or enable all 8 built-in dictionaries at once
final globalFilter = Profanity(languages: Language.codes);''',
      ),
      p([
        .text('Use '),
        code([.text('containsProfanity')]),
        .text(' for synchronous boolean checks, or '),
        code([.text('censor')]),
        .text(' to mask matches while preserving surrounding punctuation, whitespace, casing, and emoji surrogate pairs.'),
      ]),
      DocsCodeBlock(
        title: 'Detect and censor text',
        language: 'dart',
        codeText: r'''// Boolean check (case-insensitive, substring-aware)
filter.containsProfanity('You are an aSShole.'); // true
filter.containsProfanity('Hello friendly world!'); // false

// Full asterisk masking (default)
filter.censor('Hello, fucker!');
// -> Hello, ******!

// Keep first character (UTF-16 emoji surrogate-pair safe)
filter.censor('🖕bitch', censorType: .firstLetter);
// -> 🖕b****

// Pseudo-random replacement preserving uppercase/lowercase
filter.censor('FUCKER', bleepType: .random);
// -> e.g. KQPYMD''',
      ),
      DocsCallout(
        kind: .tip,
        title: 'Performance',
        children: [
          p([
            .text('Reuse a single '),
            code([.text('Profanity')]),
            .text(
              ' instance across your app or request handler. Language dictionaries are deduplicated '
              'and compiled into a single regular expression inside the constructor.',
            ),
          ]),
        ],
      ),
    ],
  );
}
