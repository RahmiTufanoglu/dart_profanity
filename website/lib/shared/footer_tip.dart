import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class const FooterTip({
  required final String badge,
  required final List<Component> children,
  super.key,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => div(classes: 'code-footer-tip', [
    span(classes: 'tip-badge', [.text(badge)]),
    span(children),
  ]);
}
