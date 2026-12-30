import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'features/docs/api_section.dart';
import 'features/docs/censoring_section.dart';
import 'features/docs/docs_banner.dart';
import 'features/docs/flutter_section.dart';
import 'features/docs/installation_section.dart';
import 'features/docs/languages_section.dart';
import 'features/docs/quick_start_section.dart';
import 'features/layout/docs_sidebar.dart';
import 'features/layout/docs_toc.dart';
import 'features/layout/site_footer.dart';
import 'features/layout/site_header.dart';

class const App({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const .fragment([
    a(href: '#main', classes: 'skip-link', [.text('Skip to documentation')]),
    SiteHeader(),
    div(classes: 'docs-shell', [
      DocsSidebar(),
      main_(id: 'main', classes: 'docs-main', [
        article(classes: 'docs-article', [
          DocsBanner(),
          InstallationSection(),
          QuickStartSection(),
          CensoringSection(),
          LanguagesSection(),
          FlutterSection(),
          ApiSection(),
          SiteFooter(),
        ]),
      ]),
      DocsToc(),
    ]),
    div(
      id: 'docs-drawer-backdrop',
      classes: 'drawer-backdrop',
      attributes: {'hidden': '', 'aria-hidden': 'true'},
      [],
    ),
  ]);
}
