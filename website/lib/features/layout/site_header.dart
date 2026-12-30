import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';
import '../../shared/site_links.dart';

class const SiteHeader({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const header(
    classes: 'docs-topbar',
    [
      div(classes: 'topbar-inner', [
        div(classes: 'topbar-left', [
          button(
            id: 'docs-menu-toggle',
            classes: 'menu-toggle',
            type: .button,
            attributes: {
              'aria-label': 'Toggle navigation',
              'aria-expanded': 'false',
              'aria-controls': 'docs-sidebar',
            },
            [Icon(.menu)],
          ),
          a(
            href: './',
            classes: 'brand',
            attributes: {'aria-label': 'dart_profanity documentation home'},
            [
              img(src: 'favicon.svg', alt: '', width: 22, height: 22),
              span([.text('dart_profanity')]),
              span(classes: 'version-pill', [.text('v2.0.0')]),
            ],
          ),
        ]),
        nav(
          classes: 'topbar-nav',
          attributes: {'aria-label': 'Top navigation'},
          [
            a(href: '#quick-start', classes: 'topbar-link', [.text('Guides')]),
            a(href: '#api-profanity', classes: 'topbar-link', [.text('API')]),
            a(
              href: pubDevUrl,
              classes: 'topbar-link',
              [
                .text('pub.dev'),
                Icon(.externalLink),
              ],
            ),
            a(
              href: repositoryUrl,
              classes: 'github-link',
              attributes: {'aria-label': 'GitHub repository'},
              [
                Icon(.github),
                span([.text('GitHub')]),
              ],
            ),
          ],
        ),
      ]),
    ],
  );
}
