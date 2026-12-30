import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';

const _navItems = <(String href, String label)>[
  ('#overview', 'Overview'),
  ('#quick-start', 'Quick Start'),
  ('#languages', 'Languages'),
  ('#api', 'API Reference'),
];

class const DocsSidebar({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => aside(
    id: 'docs-sidebar',
    classes: 'docs-sidebar',
    attributes: const {'aria-label': 'Documentation navigation'},
    [
      const div(classes: 'sidebar-mobile-header', [
        span(classes: 'sidebar-mobile-title', [.text('Documentation')]),
        button(
          id: 'docs-menu-close',
          classes: 'menu-close',
          type: .button,
          attributes: {'aria-label': 'Close navigation'},
          [Icon(.close)],
        ),
      ]),
      nav(
        classes: 'sidebar-nav',
        [
          const p(classes: 'sidebar-group-title', [.text('Documentation')]),
          ul(classes: 'sidebar-list', [
            for (final (href, label) in _navItems)
              li([
                a(href: href, classes: 'sidebar-link', [.text(label)]),
              ]),
          ]),
        ],
      ),
    ],
  );
}
