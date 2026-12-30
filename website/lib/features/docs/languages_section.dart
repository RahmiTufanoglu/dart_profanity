import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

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
        .text('Languages'),
        a(
          href: '#languages',
          classes: 'heading-anchor',
          attributes: {'aria-label': 'Link to Languages'},
          [.text('#')],
        ),
      ]),
      const p([
        .text('8 built-in dictionaries with automatic diacritic normalization (e.g. '),
        code([.text('İ/ı')]),
        .text(', '),
        code([.text('ş/ș')]),
        .text(', '),
        code([.text('ç')]),
        .text(') and UTF-16 emoji safety.'),
      ]),
      div(classes: 'lang-chips', [
        for (final (codeValue, name) in _languages)
          span(classes: 'lang-chip', [
            code([.text(codeValue)]),
            .text(name),
          ]),
      ]),
      const DocsCodeBlock(
        title: 'Multi-language & lookup',
        codeText: '''final filter = Profanity(languages: Language.codes);
final germanWords = Language.wordsFor(Language.de);''',
      ),
    ],
  );
}
