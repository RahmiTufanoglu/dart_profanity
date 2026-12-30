import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';
import 'capabilities_data.dart';

class const HighlightOutcome(final CapabilityHighlight highlight, {super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => article(
    classes: 'version-outcome ${highlight.tone.name}',
    [
      const div(
        classes: 'outcome-line',
        attributes: {'aria-hidden': 'true'},
        [span([])],
      ),
      p(classes: 'version-condition', [.text(highlight.condition)]),
      h3([Icon(highlight.icon), .text(highlight.label)]),
      p(classes: 'outcome-description', [.text(highlight.description)]),
    ],
  );
}
