import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/docs_code_block.dart';

class const InstallationSection({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'installation',
    classes: 'docs-section',
    attributes: {'aria-labelledby': 'installation-title'},
    [
      h2(id: 'installation-title', [
        .text('Installation'),
        a(href: '#installation', classes: 'heading-anchor', attributes: {'aria-label': 'Link to Installation'}, [
          .text('#'),
        ]),
      ]),
      p([
        .text('Requires Dart SDK '),
        code([.text('^3.13.0')]),
        .text('. The package has zero runtime dependencies and works in Flutter, Dart CLI, and server applications.'),
      ]),
      DocsCodeBlock(
        title: 'Terminal',
        language: 'bash',
        codeText: 'dart pub add dart_profanity',
      ),
      p([
        .text('Or add it manually to your '),
        code([.text('pubspec.yaml')]),
        .text(':'),
      ]),
      DocsCodeBlock(
        title: 'pubspec.yaml',
        language: 'yaml',
        codeText: 'dependencies:\n  dart_profanity: ^2.0.0',
      ),
    ],
  );
}
