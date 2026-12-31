import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';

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
    classes: 'container landing-section languages-section',
    attributes: const {'aria-labelledby': 'languages-title', 'data-reveal': ''},
    [
      const div(classes: 'section-header-center', [
        p(classes: 'section-eyebrow', [.text('Dictionaries')]),
        h2(id: 'languages-title', [.text('8 languages, out of the box.')]),
        p(classes: 'section-lead', [
          .text('Automatic diacritic normalization ('),
          code([.text('İ/ı')]),
          .text(', '),
          code([.text('ş/ș')]),
          .text(', '),
          code([.text('ç')]),
          .text(') and UTF-16 emoji safety.'),
        ]),
      ]),
      div(
        classes: 'lang-grid',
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
                'aria-pressed': _languages[i].$1 == 'de' ? 'true' : 'false',
                'style': '--stagger: $i;',
              },
              [
                code([.text(_languages[i].$1)]),
                span([.text(_languages[i].$2)]),
              ],
            ),
        ],
      ),
      const div(
        classes: 'lang-preview',
        attributes: {'data-spotlight': '', 'data-lang-preview': ''},
        [
          code(
            classes: 'lang-dart lang-preview-code',
            attributes: {'data-lang-preview-code': ''},
            [.text('final germanWords = Language.wordsFor(Language.de);')],
          ),
          button(
            type: .button,
            classes: 'copy-code-btn lang-copy-btn',
            attributes: {
              'data-copy-target': 'lang-preview',
              'aria-label': 'Copy snippet',
              'title': 'Copy code',
              'hidden': '',
            },
            [
              span(classes: 'copy-icon copy-icon--default', [Icon(.copy)]),
              span(classes: 'copy-icon copy-icon--done', [Icon(.check)]),
            ],
          ),
        ],
      ),
    ],
  );
}
