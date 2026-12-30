import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';
import '../../shared/site_links.dart';

class const SiteHeader({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const header(
    classes: 'site-header',
    [
      div(classes: 'nav-container', [
        a(
          href: './',
          classes: 'brand',
          attributes: {'aria-label': 'dart_profanity home'},
          [
            img(src: 'favicon.svg', alt: '', width: 28, height: 28),
            span([.text('dart_profanity')]),
          ],
        ),
        nav(
          attributes: {'aria-label': 'Main navigation'},
          [
            a(href: '#how-it-works', [.text('How it works')]),
            a(href: '#languages', [.text('Languages')]),
            a(href: '#api', [.text('API')]),
            a(
              href: repositoryUrl,
              classes: 'github-link',
              attributes: {'aria-label': 'GitHub'},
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
