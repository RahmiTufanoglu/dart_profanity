import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_nav_data.dart';

class const DocsToc({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => aside(
    classes: 'docs-toc',
    attributes: const {'aria-label': 'On this page'},
    [
      div(classes: 'toc-sticky', [
        const p(classes: 'toc-title', [.text('On this page')]),
        ul(classes: 'toc-list', [
          for (final item in docsTocItems)
            li([
              a(
                href: item.href,
                classes: 'toc-link',
                [.text(item.label)],
              ),
            ]),
        ]),
      ]),
    ],
  );
}
