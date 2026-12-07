import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// A single documented API member entry.
class const PropertyItem({
  required final String name,
  required final String type,
  final String? defaultValue,
  required final String description,
});

/// A responsive table displaying documented members for a class or API surface.
class const PropertyTable({
  required final String title,
  required final String subtitle,
  required final List<PropertyItem> items,
  final String? badge,
  super.key,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => div(classes: 'property-group', [
    div(classes: 'property-group-header', [
      div(classes: 'property-title-row', [
        h3([Component.text(title)]),
        if (badge != null) span(classes: 'property-badge', [Component.text(badge!)]),
      ]),
      p([Component.text(subtitle)]),
    ]),
    div(classes: 'property-table-container', [
      table(classes: 'property-table', [
        thead([
          tr([
            th([Component.text('Member')]),
            th([Component.text('Type')]),
            th([Component.text('Default')]),
            th([Component.text('Description')]),
          ]),
        ]),
        tbody([
          for (final item in items)
            tr([
              td(classes: 'cell-name', [
                code(classes: 'prop-name', [Component.text(item.name)]),
              ]),
              td(classes: 'cell-type', [
                code(classes: 'prop-type', [Component.text(item.type)]),
              ]),
              td(classes: 'cell-default', [
                if (item.defaultValue != null)
                  code(classes: 'prop-default', [Component.text(item.defaultValue!)])
                else
                  span(classes: 'prop-empty', [Component.text('—')]),
              ]),
              td(classes: 'cell-desc', [
                p([Component.text(item.description)]),
              ]),
            ]),
        ]),
      ]),
    ]),
  ]);
}

/// An informative helper card showcasing related enums, helpers, and usage patterns.
class const PropertyCallout({
  required final String badge,
  required final String title,
  required final String description,
  required final String codeSnippet,
  super.key,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => div(classes: 'property-callout', [
    div(classes: 'property-callout-header', [
      span(classes: 'callout-badge', [Component.text(badge)]),
      h4([Component.text(title)]),
    ]),
    p([Component.text(description)]),
    code(classes: 'callout-code', [Component.text(codeSnippet)]),
  ]);
}
