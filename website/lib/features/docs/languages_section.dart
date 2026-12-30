import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_code_block.dart';

const _languages = [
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
    attributes: const {'aria-labelledby': 'languages-title', 'data-reveal': ''},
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
      div(
        classes: 'lang-chips',
        attributes: const {
          'role': 'group',
          'aria-label': 'Preview language dictionary',
        },
        [
          for (var i = 0; i < _languages.length; i++)
            button(
              type: .button,
              classes: _languages[i].$1 == 'de'
                  ? 'lang-chip is-active'
                  : 'lang-chip',
              attributes: {
                'data-lang-chip': _languages[i].$1,
                'data-lang-name': _languages[i].$2,
                'aria-pressed': _languages[i].$1 == 'de' ? 'true' : 'false',
                'style': '--stagger: $i;',
              },
              [
                code([.text(_languages[i].$1)]),
                .text(_languages[i].$2),
              ],
            ),
        ],
      ),
      const DocsCodeBlock(
        title: 'Multi-language & lookup',
        codeId: 'lang-lookup',
        codeText: '''final filter = Profanity(languages: Language.codes);
final germanWords = Language.wordsFor(Language.de);''',
      ),
    ],
  );
}
