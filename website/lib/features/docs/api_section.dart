import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class const ApiSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'api',
    classes: 'docs-section',
    attributes: {'aria-labelledby': 'api-title', 'data-reveal': ''},
    [
      h2(id: 'api-title', [
        .text('API Reference'),
        a(
          href: '#api',
          classes: 'heading-anchor',
          attributes: {'aria-label': 'Link to API Reference'},
          [
            .text('#'),
          ],
        ),
      ]),
      div(
        classes: 'docs-table-wrap',
        attributes: {'data-reveal': '', 'data-spotlight': ''},
        [
          table(classes: 'docs-table', [
            thead([
              tr([
                th([.text('Profanity')]),
                th([.text('Default')]),
                th([.text('Description')]),
              ]),
            ]),
            tbody([
              tr(attributes: {'style': '--row-i: 0;'}, [
                td([
                  code(classes: 'cell-code', [.text('Profanity({languages})')]),
                ]),
                td([
                  code(classes: 'cell-default', [.text('const [Language.en]')]),
                ]),
                td([.text('Builds a reusable filter; compiles regex once, ignores unknown codes.')]),
              ]),
              tr(attributes: {'style': '--row-i: 1;'}, [
                td([
                  code(classes: 'cell-code', [.text('containsProfanity(text)')]),
                ]),
                td([
                  span(classes: 'cell-empty', [.text('—')]),
                ]),
                td([.text('Returns true if text matches any active dictionary term.')]),
              ]),
              tr(attributes: {'style': '--row-i: 2;'}, [
                td([
                  code(classes: 'cell-code', [.text('censor(text, {bleepType, censorType})')]),
                ]),
                td([
                  code(classes: 'cell-default', [.text('.asterisk, .full')]),
                ]),
                td([.text('Masks matches while preserving casing, punctuation, and emojis.')]),
              ]),
            ]),
          ]),
        ],
      ),
      div(
        classes: 'docs-table-wrap',
        attributes: {'data-reveal': '', 'data-spotlight': ''},
        [
          table(classes: 'docs-table', [
            thead([
              tr([
                th([.text('Type')]),
                th([.text('Members')]),
                th([.text('Notes')]),
              ]),
            ]),
            tbody([
              tr(attributes: {'style': '--row-i: 0;'}, [
                td([
                  code(classes: 'cell-type', [.text('CensorType')]),
                ]),
                td([
                  code(classes: 'cell-code', [.text('.full, .firstLetter')]),
                ]),
                td([.text('Mask whole word or keep opening character (surrogate-pair safe).')]),
              ]),
              tr(attributes: {'style': '--row-i: 1;'}, [
                td([
                  code(classes: 'cell-type', [.text('CensorBleepType')]),
                ]),
                td([
                  code(classes: 'cell-code', [.text('.asterisk, .random, .mask(length, {random})')]),
                ]),
                td([.text('Asterisk or case-preserving random replacement.')]),
              ]),
              tr(attributes: {'style': '--row-i: 2;'}, [
                td([
                  code(classes: 'cell-type', [.text('Language')]),
                ]),
                td([
                  code(classes: 'cell-code', [.text('.en–.tr, .codes, .wordsFor(code)')]),
                ]),
                td([.text('ISO 639-1 constants and built-in word lists.')]),
              ]),
            ]),
          ]),
        ],
      ),
    ],
  );
}
