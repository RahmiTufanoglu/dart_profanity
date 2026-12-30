import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_callout.dart';
import '../../shared/docs_code_block.dart';

const _languages = <(String, String)>[
  ('en', 'English'),
  ('de', 'German'),
  ('es', 'Spanish'),
  ('fr', 'French'),
  ('it', 'Italian'),
  ('nl', 'Dutch'),
  ('pt', 'Portuguese'),
  ('tr', 'Turkish'),
];

class const LanguagesSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => section(
    id: 'languages',
    classes: 'docs-section',
    attributes: const {'aria-labelledby': 'languages-title'},
    [
      const h2(id: 'languages-title', [
        .text('Languages & Normalization'),
        a(
          href: '#languages',
          classes: 'heading-anchor',
          attributes: {'aria-label': 'Link to Languages & Normalization'},
          [.text('#')],
        ),
      ]),
      const p([
        .text('Eight language dictionaries are bundled directly in Dart. Input text is normalized automatically '),
        .text('before matching so diacritics and locale-specific casing (such as Turkish '),
        code([.text('İ/ı')]),
        .text(', '),
        code([.text('ş/ș')]),
        .text(', and '),
        code([.text('ç')]),
        .text(') are handled consistently.'),
      ]),
      div(classes: 'docs-table-wrap', [
        table(classes: 'docs-table', [
          const thead([
            tr([
              th([.text('Language')]),
              th([.text('ISO 639-1')]),
              th([.text('Constant')]),
            ]),
          ]),
          tbody([
            for (final (codeValue, name) in _languages)
              tr([
                td([.text(name)]),
                td([
                  code(classes: 'cell-code-plain', [.text(codeValue)]),
                ]),
                td([
                  code(classes: 'cell-code', [.text('Language.$codeValue')]),
                ]),
              ]),
          ]),
        ]),
      ]),
      const DocsCallout(
        kind: .note,
        title: 'Inspecting dictionaries',
        children: [
          p([
            .text('Pass '),
            code([.text('Language.codes')]),
            .text(' to enable all 8 languages at once. Unknown language codes passed to '),
            code([.text('Profanity')]),
            .text(' are safely ignored, and '),
            code([.text('Language.wordsFor')]),
            .text(' returns an empty list for unsupported codes.'),
          ]),
        ],
      ),
      const DocsCodeBlock(
        title: 'Inspecting a word list',
        language: 'dart',
        codeText: 'final germanWords = Language.wordsFor(Language.de);\nfinal allCodes = Language.codes;',
      ),
    ],
  );
}
