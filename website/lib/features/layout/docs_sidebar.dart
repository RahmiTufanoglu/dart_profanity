import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_nav_data.dart';
import '../../shared/icon.dart';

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
          for (final group in docsNavGroups)
            div(classes: 'sidebar-group', [
              p(classes: 'sidebar-group-title', [.text(group.title)]),
              ul(classes: 'sidebar-list', [
                for (final item in group.items)
                  li([
                    a(
                      href: item.href,
                      classes: 'sidebar-link',
                      [.text(item.label)],
                    ),
                  ]),
              ]),
            ]),
        ],
      ),
    ],
  );
}
