import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/footer_tip.dart';
import 'code_card.dart';
import 'code_examples.dart';

class const HowItWorksSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => section(
    id: 'how-it-works',
    classes: 'how-it-works content-width',
    attributes: const {'aria-labelledby': 'how-it-works-title'},
    [
      const div(classes: 'section-heading', [
        span(classes: 'eyebrow', [.text('HOW IT WORKS')]),
        h2(id: 'how-it-works-title', [.text('Two steps to clean user input.')]),
      ]),
      div(classes: 'code-grid', [
        for (final example in codeExamples) CodeCard(example),
      ]),
      const FooterTip(
        badge: 'Tip',
        children: [
          .text('Reuse a single '),
          code([.text('Profanity')]),
          .text(
            ' instance across your app — dictionaries are deduplicated and compiled once in the constructor.',
          ),
        ],
      ),
    ],
  );
}
