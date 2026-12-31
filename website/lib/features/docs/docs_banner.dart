import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';
import '../../shared/site_links.dart';

class const DocsBanner({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'overview',
    classes: 'hero-stage',
    attributes: {'aria-labelledby': 'doc-title'},
    [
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
      div(classes: 'container hero-inner', [
        a(
          href: '#api',
          classes: 'hero-pill hero-enter',
          attributes: {'style': '--enter-i: 0;'},
          [
            span(
              classes: 'redaction-live-dot',
              attributes: {'aria-hidden': 'true'},
              [],
            ),
            span([.text('$packageVersion · Pure Dart · Zero dependencies')]),
          ],
        ),
        h1(
          id: 'doc-title',
          classes: 'hero-title hero-enter',
          attributes: {'style': '--enter-i: 1;'},
          [
            .text('Profanity filtering,'),
            br(),
            span(classes: 'hero-title-accent', [.text('built for Dart.')]),
          ],
        ),
        p(
          classes: 'hero-lead hero-enter',
          attributes: {'style': '--enter-i: 2;'},
          [
            .text(
              'Detect and censor profanity across 8 languages. '
              'Unicode-safe, emoji-aware, and compiled once.',
            ),
          ],
        ),
        div(
          classes: 'hero-actions hero-enter',
          attributes: {'style': '--enter-i: 3;'},
          [
            button(
              type: .button,
              classes: 'install-pill',
              attributes: {
                'data-copy-text': 'dart pub add dart_profanity',
                'data-magnetic': '',
                'aria-label': 'Copy install command: dart pub add dart_profanity',
              },
              [
                span(
                  classes: 'install-prompt',
                  attributes: {'aria-hidden': 'true'},
                  [.text('\$')],
                ),
                code([.text('dart pub add dart_profanity')]),
                span(
                  classes: 'install-copy-wrap',
                  attributes: {'aria-hidden': 'true'},
                  [
                    span(classes: 'copy-icon copy-icon--default', [Icon(.copy)]),
                    span(classes: 'copy-icon copy-icon--done', [Icon(.check)]),
                  ],
                ),
                span(
                  classes: 'install-copied-label',
                  attributes: {'aria-hidden': 'true'},
                  [.text('Copied')],
                ),
              ],
            ),
            a(
              href: pubDevUrl,
              classes: 'hero-secondary-btn',
              [
                .text('View on pub.dev'),
                Icon(.externalLink),
              ],
            ),
          ],
        ),
        div(
          classes: 'hero-showcase hero-enter',
          attributes: {
            'data-redaction-demo': '',
            'data-spotlight': '',
            'style': '--enter-i: 4;',
          },
          [
            div(classes: 'showcase-header', [
              div(classes: 'showcase-file', [
                span(
                  classes: 'showcase-dots',
                  attributes: {'aria-hidden': 'true'},
                  [
                    span([]),
                    span([]),
                    span([]),
                  ],
                ),
                span(classes: 'showcase-filename', [.text('example.dart')]),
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
            div(classes: 'showcase-body', [
              pre(classes: 'showcase-code-wrap', [
                code(
                  classes: 'showcase-code lang-dart',
                  attributes: {'data-redaction-code': ''},
                  [.text("filter.censor('Hello, fucker!');")],
                ),
              ]),
              div(classes: 'showcase-output', [
                span(classes: 'showcase-output-label', [.text('Output')]),
                code(
                  classes: 'redaction-result',
                  attributes: {'data-redaction-result': ''},
                  [.text('Hello, ******!')],
                ),
              ]),
            ]),
          ],
        ),
      ]),
    ],
  );
}
