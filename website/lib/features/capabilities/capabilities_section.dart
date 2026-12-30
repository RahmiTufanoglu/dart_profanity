import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'capabilities_data.dart';
import 'highlight_outcome.dart';

class const CapabilitiesSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => section(
    classes: 'version-section content-width',
    attributes: const {'aria-label': 'Core capabilities'},
    [
      div(classes: 'version-flow', [
        for (final highlight in capabilityHighlights) HighlightOutcome(highlight),
      ]),
    ],
  );
}
