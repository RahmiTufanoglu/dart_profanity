import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class const DocsBanner({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'introduction',
    classes: 'docs-section docs-intro',
    attributes: {'aria-labelledby': 'doc-title'},
    [
      div(classes: 'docs-banner', [
        div(
          classes: 'ribbed-hero-backdrop',
          attributes: {'aria-hidden': 'true'},
          [
            .element(
              tag: 'canvas',
              id: 'ribbed-glass-canvas',
              classes: 'ribbed-canvas',
              attributes: {'aria-hidden': 'true'},
            ),
            div(classes: 'ribbed-text-scrim', []),
          ],
        ),
        div(classes: 'docs-banner-inner', [
          p(classes: 'docs-breadcrumb', [.text('Documentation / Introduction')]),
          h1(id: 'doc-title', [.text('dart_profanity')]),
          p(classes: 'docs-lead', [
            .text(
              'Pure-Dart profanity detection and censoring across 8 built-in languages. '
              'Zero dependencies, Unicode-safe, and ready for Flutter, CLI, and server apps.',
            ),
          ]),
          div(classes: 'docs-meta-row', [
            span(classes: 'docs-badge', [.text('v2.0.0')]),
            span(classes: 'docs-badge', [.text('Dart ^3.13')]),
            span(classes: 'docs-badge', [.text('Zero dependencies')]),
            span(classes: 'docs-badge', [.text('8 languages')]),
            span(classes: 'docs-badge', [.text('MIT')]),
          ]),
        ]),
      ]),
      p(classes: 'docs-section-lead', [
        .text('At a glance'),
      ]),
      dl(classes: 'docs-spec-list', [
        div(classes: 'docs-spec-row', [
          dt([.text('Masking strategies')]),
          dd([
            code([.text('CensorType.full')]),
            .text(' or '),
            code([.text('CensorType.firstLetter')]),
            .text(', paired with '),
            code([.text('.asterisk')]),
            .text(' or case-preserving '),
            code([.text('.random')]),
            .text(' output.'),
          ]),
        ]),
        div(classes: 'docs-spec-row', [
          dt([.text('Unicode & normalization')]),
          dd([
            .text('Diacritic folding (e.g. Turkish '),
            code([.text('İ/ı')]),
            .text(', '),
            code([.text('ş/ș')]),
            .text(', '),
            code([.text('ç')]),
            .text('), longest-match-first matching, and UTF-16 emoji surrogate-pair safety.'),
          ]),
        ]),
        div(classes: 'docs-spec-row', [
          dt([.text('Runtime footprint')]),
          dd([
            .text('Pure Dart with zero external dependencies. Dictionaries are deduplicated and compiled once per '),
            code([.text('Profanity')]),
            .text(' instance.'),
          ]),
        ]),
      ]),
    ],
  );
}
