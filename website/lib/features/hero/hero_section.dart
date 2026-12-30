import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';
import '../../shared/site_links.dart';
import 'hero_install_command.dart';

const _metaDivider = span(
  classes: 'meta-divider',
  attributes: {'aria-hidden': 'true'},
  [.text('/')],
);

class const HeroSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    classes: 'hero',
    attributes: {'aria-labelledby': 'hero-title'},
    [
      div(
        classes: 'mesh-gradient-container',
        attributes: {'aria-hidden': 'true'},
        [
          div(classes: 'mesh-blob blob-1', []),
          div(classes: 'mesh-blob blob-2', []),
          div(classes: 'mesh-grid-overlay', []),
        ],
      ),
      div(classes: 'hero-inner', [
        h1(id: 'hero-title', [
          .text('Clean text in Dart.'),
          br(),
          span(classes: 'accent', [.text('Zero dependencies.')]),
        ]),
        p(classes: 'hero-description', [
          .text('Detect and censor profanity across 8 languages in two lines of code.'),
          br(),
          .text('Pure Dart, Unicode-safe, and ready for Flutter, CLI, and server.'),
        ]),
        div(classes: 'hero-actions', [
          a(href: '#how-it-works', classes: 'button button-primary', [.text('Get started')]),
          a(href: pubDevUrl, classes: 'button button-secondary', [
            Icon(.package),
            .text('View on pub.dev'),
          ]),
        ]),
        HeroInstallCommand(),
        div(classes: 'hero-meta', [
          span([.text('Pure Dart')]),
          _metaDivider,
          span([.text('Zero dependencies')]),
          _metaDivider,
          span([.text('8 languages')]),
          _metaDivider,
          a(href: '$repositoryUrl/blob/main/LICENSE', [.text('MIT licensed')]),
        ]),
      ]),
    ],
  );
}
