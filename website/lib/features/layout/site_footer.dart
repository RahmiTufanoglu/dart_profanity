import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/site_links.dart';

class const SiteFooter({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const footer(
    classes: 'site-footer content-width',
    [
      div(classes: 'footer-brand', [
        img(src: 'favicon.svg', alt: '', width: 22, height: 22),
        span([.text('dart_profanity')]),
      ]),
      p([
        .text('Built with '),
        a(href: jasprUrl, [.text('Jaspr')]),
        .text('. Pure Dart, zero dependencies.'),
      ]),
      a(href: repositoryUrl, [.text('Source code')]),
    ],
  );
}
