import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';

const _highlights = [
  (
    icon: AppIcon.bolt,
    title: 'Zero dependencies',
    body:
        'Pure Dart with no runtime packages. Dictionaries deduplicate and compile once per instance.',
  ),
  (
    icon: AppIcon.globe,
    title: '8 built-in languages',
    body:
        'English, German, Spanish, French, Italian, Dutch, Portuguese, and Turkish ready out of the box.',
  ),
  (
    icon: AppIcon.shield,
    title: 'Unicode & emoji safe',
    body:
        'Automatic diacritic normalization (İ/ı, ş/ș, ç) and surrogate-pair safe masking.',
  ),
];

class const HighlightsSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => section(
    classes: 'container highlights-section',
    attributes: const {'aria-label': 'Highlights'},
    [
      div(classes: 'highlights-grid', [
        for (var i = 0; i < _highlights.length; i++)
          article(
            classes: 'highlight-card',
            attributes: {
              'data-reveal': '',
              'data-spotlight': '',
              'style': '--stagger: $i;',
            },
            [
              span(classes: 'highlight-icon', [Icon(_highlights[i].icon)]),
              h3([.text(_highlights[i].title)]),
              p([.text(_highlights[i].body)]),
            ],
          ),
      ]),
    ],
  );
}
