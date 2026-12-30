import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

enum CalloutKind { tip, note }

class const DocsCallout({
  required final CalloutKind kind,
  required final String title,
  required final List<Component> children,
  super.key,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => aside(
    classes: 'docs-callout docs-callout-${kind.name}',
    [
      p(classes: 'docs-callout-title', [.text(title)]),
      div(classes: 'docs-callout-body', children),
    ],
  );
}
