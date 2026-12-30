import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/site_links.dart';

class const SiteFooter({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const footer(
    classes: 'docs-footer',
    attributes: {'data-reveal': ''},
    [
      p([.text('dart_profanity $packageVersion · MIT')]),
      div(classes: 'docs-footer-links', [
        a(href: pubDevUrl, [.text('pub.dev')]),
        a(href: repositoryUrl, [.text('GitHub')]),
      ]),
    ],
  );
}
