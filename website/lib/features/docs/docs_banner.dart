import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_code_block.dart';
import '../../shared/site_links.dart';

class const DocsBanner({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'overview',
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
          h1(id: 'doc-title', [.text('dart_profanity')]),
          p(classes: 'docs-lead', [
            .text('Detect and censor profanity across 8 languages in pure Dart. Zero dependencies.'),
          ]),
          div(classes: 'docs-meta-row', [
            span(classes: 'docs-badge', [.text(packageVersion)]),
            span(classes: 'docs-badge', [.text('Zero deps')]),
            span(classes: 'docs-badge', [.text('MIT')]),
          ]),
        ]),
      ]),
      DocsCodeBlock(
        title: 'Install',
        language: 'bash',
        codeText: 'dart pub add dart_profanity',
      ),
    ],
  );
}
