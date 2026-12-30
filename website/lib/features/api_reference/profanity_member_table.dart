import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'api_reference_data.dart';

class const ProfanityMemberTable({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => div(classes: 'property-group', [
    const div(classes: 'property-group-header', [
      div(classes: 'property-title-row', [
        h3([.text('Profanity')]),
        span(classes: 'property-badge', [.text('Class')]),
      ]),
      p([
        .text('Configure language dictionaries once, then check or censor text anywhere in Dart or Flutter.'),
      ]),
    ]),
    div(classes: 'property-table-container', [
      table(classes: 'property-table', [
        const thead([
          tr([
            th([.text('Member')]),
            th([.text('Type')]),
            th([.text('Default')]),
            th([.text('Description')]),
          ]),
        ]),
        tbody([
          for (final member in profanityMembers)
            tr([
              td(classes: 'cell-name', [
                code(classes: 'prop-name', [.text(member.name)]),
              ]),
              td(classes: 'cell-type', [
                code(classes: 'prop-type', [.text(member.type)]),
              ]),
              td(classes: 'cell-default', [
                if (member.defaultValue case final defaultValue?)
                  code(classes: 'prop-default', [.text(defaultValue)])
                else
                  const span(classes: 'prop-empty', [.text('—')]),
              ]),
              td(classes: 'cell-desc', [
                p([.text(member.description)]),
              ]),
            ]),
        ]),
      ]),
    ]),
  ]);
}
