import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/site_links.dart';

class const SiteFooter({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const footer(
    classes: 'docs-footer',
    attributes: {'data-reveal': ''},
    [
      div(classes: 'container footer-inner', [
        div(classes: 'footer-brand', [
          img(src: 'favicon.svg', alt: '', width: 20, height: 20),
          span(classes: 'footer-name', [.text('dart_profanity')]),
          span(classes: 'footer-meta', [.text('$packageVersion · MIT')]),
        ]),
        div(classes: 'docs-footer-links', [
          a(href: pubDevUrl, [.text('pub.dev')]),
          a(href: repositoryUrl, [.text('GitHub')]),
        ]),
      ]),
    ],
  );
}
