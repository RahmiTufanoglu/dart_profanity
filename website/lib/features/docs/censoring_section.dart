import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class const CensoringSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'censoring',
    classes: 'docs-section',
    attributes: {'aria-labelledby': 'censoring-title'},
    [
      h2(id: 'censoring-title', [
        .text('Censoring & Masking Modes'),
        a(
          href: '#censoring',
          classes: 'heading-anchor',
          attributes: {'aria-label': 'Link to Censoring & Masking Modes'},
          [.text('#')],
        ),
      ]),
      p([
        .text('Combine '),
        code([.text('CensorType')]),
        .text(' and '),
        code([.text('CensorBleepType')]),
        .text(' to control how detected words are replaced. Matches are resolved longest-match-first, '),
        .text('and leading UTF-16 emoji surrogate pairs are kept intact when using '),
        code([.text('CensorType.firstLetter')]),
        .text('.'),
      ]),
      div(classes: 'docs-table-wrap', [
        table(classes: 'docs-table', [
          thead([
            tr([
              th([.text('Configuration')]),
              th([.text('Input')]),
              th([.text('Output')]),
              th([.text('Behavior')]),
            ]),
          ]),
          tbody([
            tr([
              td([
                code(classes: 'cell-code', [.text('censorType: .full, bleepType: .asterisk')]),
              ]),
              td([
                code(classes: 'cell-code-plain', [.text("'Asshole'")]),
              ]),
              td([
                code(classes: 'cell-code-out', [.text("'*******'")]),
              ]),
              td([.text('Default. Replaces the entire matched term with asterisks.')]),
            ]),
            tr([
              td([
                code(classes: 'cell-code', [.text('censorType: .firstLetter, bleepType: .asterisk')]),
              ]),
              td([
                code(classes: 'cell-code-plain', [.text("'Asshole'")]),
              ]),
              td([
                code(classes: 'cell-code-out', [.text("'A******'")]),
              ]),
              td([.text('Preserves the opening character and masks the remainder.')]),
            ]),
            tr([
              td([
                code(classes: 'cell-code', [.text('censorType: .firstLetter')]),
              ]),
              td([
                code(classes: 'cell-code-plain', [.text("'🖕bitch'")]),
              ]),
              td([
                code(classes: 'cell-code-out', [.text("'🖕b****'")]),
              ]),
              td([.text('Handles leading emojis and surrogate pairs without splitting code points.')]),
            ]),
            tr([
              td([
                code(classes: 'cell-code', [.text('bleepType: .random')]),
              ]),
              td([
                code(classes: 'cell-code-plain', [.text("'FUCKER'")]),
              ]),
              td([
                code(classes: 'cell-code-out', [.text("'KQPYMD'")]),
              ]),
              td([.text('Replaces characters with pseudo-random letters preserving original casing.')]),
            ]),
          ]),
        ]),
      ]),
    ],
  );
}
