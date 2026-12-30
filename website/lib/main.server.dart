import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import 'app.dart';
import 'main.server.options.dart';

void main() {
  Jaspr.initializeApp(options: defaultServerOptions);
  runApp(
    const Document(
      lang: 'en',
      base: './',
      title: 'dart_profanity — Clean text in Dart. Zero dependencies.',
      meta: {
        'description':
            'Detect and censor profanity across 8 languages in pure Dart. '
            'Flexible masking, Unicode-safe, zero dependencies.',
        'theme-color': '#111113',
      },
      head: [
        link(rel: 'icon', href: 'favicon.svg', type: 'image/svg+xml'),
        link(rel: 'stylesheet', href: 'styles.css'),
        script(src: 'site.js', defer: true),
      ],
      body: App(),
    ),
  );
}
