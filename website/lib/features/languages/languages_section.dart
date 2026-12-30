import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/footer_tip.dart';
import 'supported_languages.dart';

class const LanguagesSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => section(
    id: 'languages',
    classes: 'languages-section content-width',
    attributes: const {'aria-labelledby': 'languages-title'},
    [
      const div(classes: 'section-heading', [
        span(classes: 'eyebrow', [.text('BUILT-IN DICTIONARIES')]),
        h2(id: 'languages-title', [.text('8 languages out of the box.')]),
      ]),
      div(classes: 'language-grid', [
        for (final MapEntry(key: langCode, value: name) in supportedLanguages.entries)
          div(classes: 'language-card', [
            div(classes: 'language-card-top', [
              span(classes: 'language-name', [.text(name)]),
              span(classes: 'language-iso', [.text(langCode.toUpperCase())]),
            ]),
            code(classes: 'language-constant', [.text('Language.$langCode')]),
          ]),
      ]),
      const FooterTip(
        badge: 'Note',
        children: [
          .text('Pass '),
          code([.text('Language.codes')]),
          .text(
            ' to enable all 8 languages at once. Special characters like Turkish İ/ı, ş/ș, and ç '
            'are normalized automatically.',
          ),
        ],
      ),
    ],
  );
}
