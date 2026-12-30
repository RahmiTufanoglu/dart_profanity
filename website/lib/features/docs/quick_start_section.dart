import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_code_block.dart';

class const QuickStartSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'quick-start',
    classes: 'docs-section',
    attributes: {'aria-labelledby': 'quick-start-title', 'data-reveal': ''},
    [
      h2(id: 'quick-start-title', [
        .text('Quick Start'),
        a(
          href: '#quick-start',
          classes: 'heading-anchor',
          attributes: {'aria-label': 'Link to Quick Start'},
          [
            .text('#'),
          ],
        ),
      ]),
      p([
        .text('Create a '),
        code([.text('Profanity')]),
        .text(' filter (defaults to '),
        code([.text('Language.en')]),
        .text(') and call '),
        code([.text('containsProfanity')]),
        .text(' or '),
        code([.text('censor')]),
        .text('.'),
      ]),
      DocsCodeBlock(
        title: 'example.dart',
        codeText: r'''import 'package:dart_profanity/dart_profanity.dart';

final filter = Profanity();

filter.containsProfanity('You are an aSShole.'); // true

filter.censor('Hello, fucker!'); // Hello, ******!
filter.censor('🖕bitch', censorType: .firstLetter); // 🖕b****
filter.censor('FUCKER', bleepType: .random); // e.g. KQPYMD''',
      ),
      aside(
        classes: 'docs-callout docs-callout-tip',
        attributes: {'data-reveal': '', 'data-spotlight': ''},
        [
          p(classes: 'docs-callout-title', [.text('Tip')]),
          div(classes: 'docs-callout-body', [
            p([
              .text('Reuse a single '),
              code([.text('Profanity')]),
              .text(' instance — dictionaries are deduplicated and compiled once.'),
            ]),
          ]),
        ],
      ),
    ],
  );
}
