import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_code_block.dart';

const _basicCode = r'''import 'package:dart_profanity/dart_profanity.dart';

final filter = Profanity();

filter.containsProfanity('You are an aSShole.'); // true
filter.censor('Hello, fucker!'); // Hello, ******!''';

class const QuickStartSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'quick-start',
    classes: 'container landing-section',
    attributes: {'aria-labelledby': 'quick-start-title', 'data-reveal': ''},
    [
      div(classes: 'split-grid', [
        div(classes: 'split-copy', [
          p(classes: 'section-eyebrow', [.text('Quick Start')]),
          h2(id: 'quick-start-title', [
            .text('Three lines to clean text.'),
          ]),
          p(classes: 'section-lead', [
            .text('Create a '),
            code([.text('Profanity')]),
            .text(' filter (defaults to '),
            code([.text('Language.en')]),
            .text(') and detect or censor text immediately.'),
          ]),
          div(
            classes: 'example-tabs',
            attributes: {'role': 'tablist', 'aria-label': 'Code examples'},
            [
              button(
                type: .button,
                classes: 'example-tab is-active',
                attributes: {
                  'data-example-tab': 'basic',
                  'role': 'tab',
                  'aria-selected': 'true',
                },
                [
                  span(classes: 'example-tab-title', [.text('Basic usage')]),
                  span(classes: 'example-tab-sub', [.text('Detect & censor with defaults')]),
                ],
              ),
              button(
                type: .button,
                classes: 'example-tab',
                attributes: {
                  'data-example-tab': 'masking',
                  'role': 'tab',
                  'aria-selected': 'false',
                },
                [
                  span(classes: 'example-tab-title', [.text('Masking modes')]),
                  span(classes: 'example-tab-sub', [.text('firstLetter, random & fixed mask')]),
                ],
              ),
              button(
                type: .button,
                classes: 'example-tab',
                attributes: {
                  'data-example-tab': 'multilang',
                  'role': 'tab',
                  'aria-selected': 'false',
                },
                [
                  span(classes: 'example-tab-title', [.text('Multi-language')]),
                  span(classes: 'example-tab-sub', [.text('Combine all 8 dictionaries')]),
                ],
              ),
            ],
          ),
          p(classes: 'inline-tip', [
            span(classes: 'inline-tip-badge', [.text('Tip')]),
            .text('Reuse one '),
            code([.text('Profanity')]),
            .text(' instance — dictionaries compile once.'),
          ]),
        ]),
        div(classes: 'split-code', [
          DocsCodeBlock(
            title: 'example.dart',
            codeId: 'quickstart-code',
            reveal: false,
            codeText: _basicCode,
          ),
        ]),
      ]),
    ],
  );
}
