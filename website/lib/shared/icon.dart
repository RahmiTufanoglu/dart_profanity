import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

enum const AppIcon(final String pathData) {
  copy('M9 9h11v11H9zM5 15H3V3h12v2'),
  check('M20 6 9 17l-5-5'),
  github(
    'M9 19c-4 1-4-2-6-2m12 5v-3.5c0-1 .1-1.5-.5-2 3-.3 6-1.5 6-6'
    'A4.7 4.7 0 0 0 19 7c.2-1 .1-2-.3-3 0 0-1.2-.4-3.7 1'
    'a13 13 0 0 0-6 0C6.5 3.6 5.3 4 5.3 4 4.9 5 4.8 6 5 7'
    'a4.7 4.7 0 0 0-1.5 3.5c0 4.5 3 5.7 6 6-.6.5-.6 1.1-.5 2V22',
  ),
  menu('M4 7h16M4 12h16M4 17h16'),
  close('M6 6l12 12M18 6 6 18'),
  bolt('M13 2 3 14h7l-1 8 10-12h-7l1-8z'),
  globe(
    'M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Z'
    'M2 12h20'
    'M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10Z',
  ),
  shield('M12 3 20 6.5v5.5c0 4.6-3.3 8-8 9.6-4.7-1.6-8-5-8-9.6V6.5L12 3Z'),
  externalLink('M14 4h6v6M10 14 20 4M18 13v5a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h5'),
}

class const Icon(final AppIcon icon, {super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => svg(
    viewBox: '0 0 24 24',
    classes: 'icon',
    attributes: const {
      'fill': 'none',
      'stroke': 'currentColor',
      'stroke-width': '1.6',
      'stroke-linecap': 'round',
      'stroke-linejoin': 'round',
      'aria-hidden': 'true',
    },
    [path(d: icon.pathData, const [])],
  );
}
