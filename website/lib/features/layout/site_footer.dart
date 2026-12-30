import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/site_links.dart';

class const SiteFooter({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const footer(
    classes: 'docs-footer',
    [
      p([.text('dart_profanity v2.0.0 · MIT License')]),
      div(classes: 'docs-footer-links', [
        a(href: jasprUrl, [.text('Jaspr')]),
        a(href: pubDevUrl, [.text('pub.dev')]),
        a(href: repositoryUrl, [.text('GitHub')]),
      ]),
    ],
  );
}
