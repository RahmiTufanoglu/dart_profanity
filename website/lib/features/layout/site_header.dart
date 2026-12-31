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
        a(
          href: './',
          classes: 'brand',
          attributes: {'aria-label': 'dart_profanity home'},
          [
            img(src: 'favicon.svg', alt: '', width: 24, height: 24),
            span([.text('dart_profanity')]),
          ],
        ),
        nav(
          classes: 'topbar-center',
          attributes: {'aria-label': 'Sections'},
          [
            div(
              classes: 'nav-links',
              attributes: {'data-nav-links': ''},
              [
                span(
                  classes: 'nav-indicator',
                  attributes: {
                    'aria-hidden': 'true',
                    'data-nav-indicator': '',
                  },
                  [],
                ),
                a(
                  href: '#quick-start',
                  classes: 'nav-link',
                  attributes: {'data-nav-target': 'quick-start'},
                  [.text('Quick Start')],
                ),
                a(
                  href: '#languages',
                  classes: 'nav-link',
                  attributes: {'data-nav-target': 'languages'},
                  [.text('Languages')],
                ),
                a(
                  href: '#api',
                  classes: 'nav-link',
                  attributes: {'data-nav-target': 'api'},
                  [.text('API')],
                ),
              ],
            ),
          ],
        ),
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
