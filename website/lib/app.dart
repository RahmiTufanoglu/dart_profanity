import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'features/api_reference/api_section.dart';
import 'features/capabilities/capabilities_section.dart';
import 'features/hero/hero_section.dart';
import 'features/how_it_works/how_it_works_section.dart';
import 'features/languages/languages_section.dart';
import 'features/layout/site_footer.dart';
import 'features/layout/site_header.dart';

class const App({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const .fragment([
    a(href: '#main', classes: 'skip-link', [.text('Skip to content')]),
    SiteHeader(),
    main_(id: 'main', [
      HeroSection(),
      CapabilitiesSection(),
      HowItWorksSection(),
      LanguagesSection(),
      ApiSection(),
    ]),
    SiteFooter(),
  ]);
}
