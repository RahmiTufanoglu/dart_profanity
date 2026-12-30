import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';

class const DocsCodeBlock({
  required final String title,
  required final String codeText,
  final String language = 'dart',
  final String? codeId,
  final bool reveal = true,
  final String? extraClasses,
  super.key,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => div(
    classes: extraClasses != null
        ? 'docs-code-block $extraClasses'
        : 'docs-code-block',
    attributes: {
      'data-spotlight': '',
      if (reveal) 'data-reveal': '',
      'data-code-id': ?codeId,
    },
    [
      div(classes: 'docs-code-header', [
        span(classes: 'docs-code-title', [.text(title)]),
        const div(classes: 'docs-code-actions', [
          span(
            classes: 'copy-feedback',
            attributes: {'aria-hidden': 'true'},
            [.text('Copied')],
          ),
          button(
            classes: 'copy-code-btn',
            type: .button,
            attributes: {
              'aria-label': 'Copy code snippet',
              'title': 'Copy code',
              'hidden': '',
            },
            [
              span(classes: 'copy-icon copy-icon--default', [Icon(.copy)]),
              span(classes: 'copy-icon copy-icon--done', [Icon(.check)]),
            ],
          ),
        ]),
      ]),
      pre([
        code(classes: 'lang-$language', [.text(codeText)]),
      ]),
    ],
  );
}
