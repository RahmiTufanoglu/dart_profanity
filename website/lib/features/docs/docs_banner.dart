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
          h1(
            id: 'doc-title',
            classes: 'hero-enter',
            attributes: {'style': '--enter-i: 0;'},
            [.text('dart_profanity')],
          ),
          p(
            classes: 'docs-lead hero-enter',
            attributes: {'style': '--enter-i: 1;'},
            [
              .text(
                'Detect and censor profanity across 8 languages in pure Dart. Zero dependencies.',
              ),
            ],
          ),
          div(
            classes: 'docs-meta-row hero-enter',
            attributes: {'style': '--enter-i: 2;'},
            [
              span(
                classes: 'docs-badge',
                attributes: {'style': '--badge-i: 0;'},
                [.text(packageVersion)],
              ),
              span(
                classes: 'docs-badge',
                attributes: {'style': '--badge-i: 1;'},
                [.text('Zero deps')],
              ),
              span(
                classes: 'docs-badge',
                attributes: {'style': '--badge-i: 2;'},
                [.text('MIT')],
              ),
            ],
          ),
          div(
            classes: 'redaction-demo hero-enter',
            attributes: {'data-redaction-demo': '', 'style': '--enter-i: 3;'},
            [
              div(classes: 'redaction-demo-top', [
                span(classes: 'redaction-demo-label', [
                  span(
                    classes: 'redaction-live-dot',
                    attributes: {'aria-hidden': 'true'},
                    [],
                  ),
                  .text('Live filter'),
                ]),
                div(
                  classes: 'redaction-modes',
                  attributes: {'role': 'group', 'aria-label': 'Censor mode'},
                  [
                    button(
                      type: .button,
                      classes: 'redaction-mode-btn is-active',
                      attributes: {
                        'data-redaction-mode': 'full',
                        'aria-pressed': 'true',
                      },
                      [.text('.full')],
                    ),
                    button(
                      type: .button,
                      classes: 'redaction-mode-btn',
                      attributes: {
                        'data-redaction-mode': 'firstLetter',
                        'aria-pressed': 'false',
                      },
                      [.text('.firstLetter')],
                    ),
                    button(
                      type: .button,
                      classes: 'redaction-mode-btn',
                      attributes: {
                        'data-redaction-mode': 'random',
                        'aria-pressed': 'false',
                      },
                      [.text('.random')],
                    ),
                  ],
                ),
              ]),
              div(classes: 'redaction-output', [
                span(
                  classes: 'redaction-input',
                  attributes: {'data-redaction-input': ''},
                  [.text('Hello, fucker!')],
                ),
                span(
                  classes: 'redaction-arrow',
                  attributes: {'aria-hidden': 'true'},
                  [.text('→')],
                ),
                code(
                  classes: 'redaction-result',
                  attributes: {'data-redaction-result': ''},
                  [.text('Hello, ******!')],
                ),
              ]),
            ],
          ),
        ]),
      ]),
      DocsCodeBlock(
        title: 'Install',
        language: 'bash',
        codeText: 'dart pub add dart_profanity',
        reveal: false,
        extraClasses: 'hero-enter hero-install',
      ),
    ],
  );
}
