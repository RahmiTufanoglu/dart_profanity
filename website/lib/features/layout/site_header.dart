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
              span(classes: 'version-pill', [.text(packageVersion)]),
            ],
          ),
        ]),
        nav(
          classes: 'topbar-nav',
          attributes: {'aria-label': 'External links'},
          [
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
              attributes: {
                'aria-label': 'GitHub repository',
                'data-magnetic': '',
              },
              [
                Icon(.github),
                span([.text('GitHub')]),
              ],
            ),
          ],
        ),
      ]),
      div(
        classes: 'scroll-progress',
        attributes: {'aria-hidden': 'true'},
        [],
      ),
    ],
  );
}
