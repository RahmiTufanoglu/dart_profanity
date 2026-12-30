import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';

const _navItems = [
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
          div(classes: 'sidebar-list-wrap', [
            const span(
              classes: 'sidebar-indicator',
              attributes: {
                'aria-hidden': 'true',
                'data-sidebar-indicator': '',
              },
              [],
            ),
            ul(classes: 'sidebar-list', [
              for (var i = 0; i < _navItems.length; i++)
                li(
                  attributes: {'style': '--stagger: $i;'},
                  [
                    a(
                      href: _navItems[i].$1,
                      classes: 'sidebar-link',
                      [.text(_navItems[i].$2)],
                    ),
                  ],
                ),
            ]),
          ]),
        ],
      ),
    ],
  );
}
