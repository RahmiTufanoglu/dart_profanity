# dart_profanity website

A compact landing page for `dart_profanity` built with Jaspr in static rendering mode.
The page is pre-rendered to HTML; `site.js` progressively enhances the install command and code cards with clipboard copy actions.

## Development

Requires Dart SDK `^3.13.0` and Jaspr CLI `0.24.0-beta.3` or compatible. This is an independent Dart project, separate from the root `dart_profanity` package.

```sh
cd website
dart pub get
jaspr serve --port 8080
```

## Production

```sh
cd website
dart analyze
jaspr build
```

Deploy the generated contents of `build/jaspr/` to any static host. Asset paths are relative so the site also works under a subdirectory.

- `lib/app.dart`: root page composition.
- `lib/features/`: feature-first landing page sections, data models, and copy.
- `lib/shared/`: shared links, SVG icon component, and reusable UI primitives.
- `lib/main.server.dart`: document metadata and asset links.
- `web/styles.css`: responsive obsidian-and-lilac design tokens and layout.
- `web/site.js`: clipboard copy feedback.
