import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../shared/icon.dart';

class const HeroInstallCommand({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const .fragment([
    div(classes: 'install-command', [
      span(
        classes: 'terminal-prompt',
        attributes: {'aria-hidden': 'true'},
        [.text(r'$')],
      ),
      code(id: 'install-command', [.text('dart pub add dart_profanity')]),
      button(
        id: 'copy-command',
        type: .button,
        attributes: {
          'aria-label': 'Copy installation command',
          'hidden': '',
        },
        [Icon(.copy)],
      ),
    ]),
    p(
      id: 'copy-status',
      classes: 'copy-status',
      attributes: {'role': 'status', 'aria-live': 'polite'},
      [],
    ),
  ]);
}
