import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';

class const DocsCodeBlock({
  required final String codeText,
  final String? title,
  final String language = 'dart',
  super.key,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => div(
    classes: 'docs-code-block',
    attributes: {'data-lang': language},
    [
      div(classes: 'docs-code-header', [
        span(classes: 'docs-code-title', [.text(title ?? language)]),
        const button(
          classes: 'copy-code-btn',
          type: .button,
          attributes: {
            'aria-label': 'Copy code snippet',
            'title': 'Copy code',
            'hidden': '',
          },
          [Icon(.copy)],
        ),
      ]),
      pre([
        code(classes: 'lang-$language', [.text(codeText)]),
      ]),
    ],
  );
}
