import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_code_block.dart';

class const FlutterSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'flutter',
    classes: 'docs-section',
    attributes: {'aria-labelledby': 'flutter-title'},
    [
      h2(id: 'flutter-title', [
        .text('Flutter Integration'),
        a(
          href: '#flutter',
          classes: 'heading-anchor',
          attributes: {'aria-label': 'Link to Flutter Integration'},
          [.text('#')],
        ),
      ]),
      p([
        .text('Because '),
        code([.text('containsProfanity')]),
        .text(' runs synchronously over a precompiled regular expression, it integrates directly with '),
        code([.text('TextFormField.validator')]),
        .text(' and chat submission pipelines without async overhead.'),
      ]),
      DocsCodeBlock(
        title: 'TextFormField validator',
        language: 'dart',
        codeText: r'''final filter = Profanity(languages: Language.codes);

TextFormField(
  decoration: const InputDecoration(labelText: 'Username'),
  validator: (value) {
    if (value != null && filter.containsProfanity(value)) {
      return 'Please avoid inappropriate language.';
    }
    return null;
  },
);''',
      ),
    ],
  );
}
