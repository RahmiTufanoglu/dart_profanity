import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icon.dart';

/// A card presenting a numbered usage step and highlighted Dart code snippet.
class const CodeCard({
  required final String step,
  required final String title,
  required final String description,
  required final String snippet,
  super.key,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => article(classes: 'code-card', [
    div(classes: 'code-card-header', [
      span(classes: 'step-badge', [Component.text(step)]),
      div(classes: 'code-card-title-group', [
        h3([Component.text(title)]),
        p([Component.text(description)]),
      ]),
      button(
        classes: 'copy-code-btn',
        type: ButtonType.button,
        attributes: const {
          'aria-label': 'Copy code snippet',
          'title': 'Copy code',
          'hidden': '',
        },
        [const Icon('copy')],
      ),
    ]),
    pre([
      code([Component.text(snippet)]),
    ]),
  ]);
}
