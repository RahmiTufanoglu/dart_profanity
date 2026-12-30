import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'api_reference_data.dart';

class const PropertyCallout(final ApiCallout callout, {super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => div(classes: 'property-callout', [
    div(classes: 'property-callout-header', [
      span(classes: 'callout-badge', [.text(callout.badge)]),
      h4([.text(callout.title)]),
    ]),
    p([.text(callout.description)]),
    code(classes: 'callout-code', [.text(callout.codeSnippet)]),
  ]);
}
