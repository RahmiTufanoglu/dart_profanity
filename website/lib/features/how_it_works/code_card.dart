import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';
import 'code_examples.dart';

class const CodeCard(final CodeExample example, {super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => article(classes: 'code-card', [
    div(classes: 'code-card-header', [
      span(classes: 'step-badge', [.text(example.step)]),
      div(classes: 'code-card-title-group', [
        h3([.text(example.title)]),
        p([.text(example.description)]),
      ]),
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
      code([.text(example.snippet)]),
    ]),
  ]);
}
