import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

enum const AppIcon(final String pathData) {
  package('m12 3 9 5v8l-9 5-9-5V8l9-5Zm0 9 9-4M12 12 3 8m9 4v9M7.5 5.5l9 5V15'),
  copy('M9 9h11v11H9zM5 15H3V3h12v2'),
  shield('m12 3 8 4v5c0 5-8 9-8 9s-8-4-8-9V7l8-4Zm-4 9 3 3 5-6'),
  sliders('M4 7h8m4 0h4M4 17h3m4 0h9M12 4v6m-5 4v6'),
  globe(
    'M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20ZM2 12h20'
    'M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 '
    '15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10Z',
  ),
  github(
    'M9 19c-4 1-4-2-6-2m12 5v-3.5c0-1 .1-1.5-.5-2 3-.3 6-1.5 6-6'
    'A4.7 4.7 0 0 0 19 7c.2-1 .1-2-.3-3 0 0-1.2-.4-3.7 1'
    'a13 13 0 0 0-6 0C6.5 3.6 5.3 4 5.3 4 4.9 5 4.8 6 5 7'
    'a4.7 4.7 0 0 0-1.5 3.5c0 4.5 3 5.7 6 6-.6.5-.6 1.1-.5 2V22',
  ),
  menu('M4 7h16M4 12h16M4 17h16'),
  close('M6 6l12 12M18 6 6 18'),
  externalLink('M14 4h6v6M10 14 20 4M18 13v5a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h5'),
  check('M5 13l4 4L19 7'),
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
