import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'api_reference_data.dart';
import 'profanity_member_table.dart';
import 'property_callout.dart';

class const ApiSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => section(
    id: 'api',
    classes: 'properties-section content-width',
    attributes: const {'aria-labelledby': 'api-title'},
    [
      const div(classes: 'section-heading', [
        span(classes: 'eyebrow', [.text('API REFERENCE')]),
        h2(id: 'api-title', [.text('Small surface. Complete control.')]),
      ]),
      const ProfanityMemberTable(),
      div(classes: 'callout-grid', [
        for (final callout in apiCallouts) PropertyCallout(callout),
      ]),
    ],
  );
}
