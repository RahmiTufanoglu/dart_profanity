import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'components/code_card.dart';
import 'components/icon.dart';

/// GitHub repository URL for `dart_profanity`.
const String repositoryUrl = 'https://github.com/RahmiTufanoglu/dart_profanity';

/// pub.dev package page URL for `dart_profanity`.
const String pubDevUrl = 'https://pub.dev/packages/dart_profanity';

/// Documented API members for `Profanity`: (member, return/param type, default value, description).
const List<(String, String, String?, String)> profanityMembers = [
  (
    'Profanity({languages})',
    'List<String>',
    'const [Language.en]',
    'Builds a reusable filter for the selected language codes. Deduplicates words and compiles the regex once; unknown codes are ignored.',
  ),
  (
    'containsProfanity(text)',
    'bool',
    null,
    'Returns true if text contains any term from the active dictionaries (false for empty input or an empty dictionary).',
  ),
  (
    'censor(text, {bleepType, censorType})',
    'String',
    '.asterisk, .full',
    'Masks all detected profanity while preserving punctuation, whitespace, original casing, and UTF-16 emoji surrogate pairs.',
  ),
];

/// All 8 built-in language dictionaries supported by `dart_profanity`.
const Map<String, String> supportedLanguages = {
  'en': 'English',
  'de': 'German',
  'es': 'Spanish',
  'fr': 'French',
  'it': 'Italian',
  'nl': 'Dutch',
  'pt': 'Portuguese',
  'tr': 'Turkish',
};

/// A compact, statically rendered introduction to the `dart_profanity` package.
class const App({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => Component.fragment([
    a(href: '#main', classes: 'skip-link', [Component.text('Skip to content')]),
    header(classes: 'site-header', [
      div(classes: 'nav-container', [
        a(
          href: './',
          classes: 'brand',
          attributes: const {'aria-label': 'dart_profanity home'},
          [
            img(src: 'favicon.svg', alt: '', width: 28, height: 28),
            span([Component.text('dart_profanity')]),
          ],
        ),
        nav(
          attributes: const {'aria-label': 'Main navigation'},
          [
            a(href: '#how-it-works', [Component.text('How it works')]),
            a(href: '#languages', [Component.text('Languages')]),
            a(href: '#api', [Component.text('API')]),
            a(
              href: repositoryUrl,
              classes: 'github-link',
              attributes: const {'aria-label': 'GitHub'},
              [
                const Icon('github'),
                span([Component.text('GitHub')]),
              ],
            ),
          ],
        ),
      ]),
    ]),
    main_(id: 'main', [
      section(
        classes: 'hero',
        attributes: const {'aria-labelledby': 'hero-title'},
        [
          div(
            classes: 'mesh-gradient-container',
            attributes: const {'aria-hidden': 'true'},
            [
              div(classes: 'mesh-blob blob-1', []),
              div(classes: 'mesh-blob blob-2', []),
              div(classes: 'mesh-grid-overlay', []),
            ],
          ),
          div(classes: 'hero-inner', [
            h1(id: 'hero-title', [
              Component.text('Clean text in Dart.'),
              br(),
              span(classes: 'accent', [Component.text('Zero dependencies.')]),
            ]),
            p(classes: 'hero-description', [
              Component.text('Detect and censor profanity across 8 languages in two lines of code.'),
              br(),
              Component.text('Pure Dart, Unicode-safe, and ready for Flutter, CLI, and server.'),
            ]),
            div(classes: 'hero-actions', [
              a(href: '#how-it-works', classes: 'button button-primary', [Component.text('Get started')]),
              a(href: pubDevUrl, classes: 'button button-secondary', [
                const Icon('package'),
                Component.text('View on pub.dev'),
              ]),
            ]),
            div(classes: 'install-command', [
              span(classes: 'terminal-prompt', attributes: const {'aria-hidden': 'true'}, [Component.text(r'$')]),
              code(id: 'install-command', [Component.text('dart pub add dart_profanity')]),
              button(
                id: 'copy-command',
                type: ButtonType.button,
                attributes: const {'aria-label': 'Copy installation command', 'hidden': ''},
                [const Icon('copy')],
              ),
            ]),
            p(
              id: 'copy-status',
              classes: 'copy-status',
              attributes: const {'role': 'status', 'aria-live': 'polite'},
              [],
            ),
            div(classes: 'hero-meta', [
              span([Component.text('Pure Dart')]),
              span(classes: 'meta-divider', attributes: const {'aria-hidden': 'true'}, [Component.text('/')]),
              span([Component.text('Zero dependencies')]),
              span(classes: 'meta-divider', attributes: const {'aria-hidden': 'true'}, [Component.text('/')]),
              span([Component.text('8 languages')]),
              span(classes: 'meta-divider', attributes: const {'aria-hidden': 'true'}, [Component.text('/')]),
              a(href: '$repositoryUrl/blob/main/LICENSE', [Component.text('MIT licensed')]),
            ]),
          ]),
        ],
      ),
      section(
        classes: 'version-section content-width',
        attributes: const {'aria-label': 'Core capabilities'},
        [
          div(classes: 'version-flow', [
            const HighlightOutcome(
              tone: 'required',
              icon: 'shield',
              label: 'Full masking',
              condition: 'CensorType.full (default)',
              description: 'Replaces the entire matched word with asterisks or case-preserving random letters — "Asshole" becomes "*******".',
            ),
            const HighlightOutcome(
              tone: 'optional',
              icon: 'sliders',
              label: 'First-letter hint',
              condition: 'CensorType.firstLetter',
              description: 'Keeps the opening character (including emoji surrogate pairs) intact while masking the rest — "Asshole" becomes "A******".',
            ),
            const HighlightOutcome(
              tone: 'current',
              icon: 'globe',
              label: 'Multi-language & smart',
              condition: '8 built-in dictionaries',
              description: 'Mix any languages in one filter. Longest-match-first matching, diacritic normalization, and formatting preserved.',
            ),
          ]),
        ],
      ),
      section(
        id: 'how-it-works',
        classes: 'how-it-works content-width',
        attributes: const {'aria-labelledby': 'how-it-works-title'},
        [
          div(classes: 'section-heading', [
            span(classes: 'eyebrow', [Component.text('HOW IT WORKS')]),
            h2(id: 'how-it-works-title', [Component.text('Two steps to clean user input.')]),
          ]),
          div(classes: 'code-grid', [
            const CodeCard(
              step: '1',
              title: 'Create a filter once',
              description: 'Pick English by default, combine selected languages, or enable all 8 dictionaries at once.',
              snippet: r'''import 'package:dart_profanity/dart_profanity.dart';

// Defaults to English ([Language.en])
final filter = Profanity();

// Combine specific languages in one filter
final euFilter = Profanity(
  languages: const [Language.en, Language.de, Language.fr, Language.es],
);

// Or enable all 8 built-in dictionaries at once
final globalFilter = Profanity(languages: Language.codes);''',
            ),
            const CodeCard(
              step: '2',
              title: 'Detect or censor anywhere',
              description:
                  'Check strings in validators or mask profanity while keeping punctuation, emojis, and casing intact.',
              snippet: r'''// Boolean check (case-insensitive, substring-aware)
filter.containsProfanity('You are an aSShole.'); // true
filter.containsProfanity('Hello friendly world!'); // false

// Full asterisk masking (default)
filter.censor('Hello, fucker!');
// -> Hello, ******!

// Keep first character (UTF-16 emoji surrogate-pair safe)
filter.censor('🖕bitch', censorType: .firstLetter);
// -> 🖕b****

// Pseudo-random replacement preserving uppercase/lowercase
filter.censor('FUCKER', bleepType: .random);
// -> e.g. KQPYMD''',
            ),
          ]),
          div(classes: 'code-footer-tip', [
            span(classes: 'tip-badge', [Component.text('Tip')]),
            span([Component.text('Reuse a single ')]),
            code([Component.text('Profanity')]),
            span([
              Component.text(
                ' instance across your app — dictionaries are deduplicated and compiled once in the constructor.',
              ),
            ]),
          ]),
        ],
      ),
      section(
        id: 'languages',
        classes: 'languages-section content-width',
        attributes: const {'aria-labelledby': 'languages-title'},
        [
          div(classes: 'section-heading', [
            span(classes: 'eyebrow', [Component.text('BUILT-IN DICTIONARIES')]),
            h2(id: 'languages-title', [Component.text('8 languages out of the box.')]),
          ]),
          div(classes: 'language-grid', [
            for (final MapEntry(key: langCode, value: name) in supportedLanguages.entries)
              div(classes: 'language-card', [
                div(classes: 'language-card-top', [
                  span(classes: 'language-name', [Component.text(name)]),
                  span(classes: 'language-iso', [Component.text(langCode.toUpperCase())]),
                ]),
                code(classes: 'language-constant', [Component.text('Language.$langCode')]),
              ]),
          ]),
          div(classes: 'code-footer-tip', [
            span(classes: 'tip-badge', [Component.text('Note')]),
            span([Component.text('Pass ')]),
            code([Component.text('Language.codes')]),
            span([
              Component.text(
                ' to enable all 8 languages at once. Special characters like Turkish İ/ı, ş/ș, and ç are normalized automatically.',
              ),
            ]),
          ]),
        ],
      ),
      section(
        id: 'api',
        classes: 'properties-section content-width',
        attributes: const {'aria-labelledby': 'api-title'},
        [
          div(classes: 'section-heading', [
            span(classes: 'eyebrow', [Component.text('API REFERENCE')]),
            h2(id: 'api-title', [Component.text('Small surface. Complete control.')]),
          ]),
          div(classes: 'property-group', [
            div(classes: 'property-group-header', [
              div(classes: 'property-title-row', [
                h3([Component.text('Profanity')]),
                span(classes: 'property-badge', [Component.text('Class')]),
              ]),
              p([
                Component.text(
                  'Configure language dictionaries once, then check or censor text anywhere in Dart or Flutter.',
                ),
              ]),
            ]),
            div(classes: 'property-table-container', [
              table(classes: 'property-table', [
                thead([
                  tr([
                    th([Component.text('Member')]),
                    th([Component.text('Type')]),
                    th([Component.text('Default')]),
                    th([Component.text('Description')]),
                  ]),
                ]),
                tbody([
                  for (final (name, type, defaultValue, description) in profanityMembers)
                    tr([
                      td(classes: 'cell-name', [
                        code(classes: 'prop-name', [Component.text(name)]),
                      ]),
                      td(classes: 'cell-type', [
                        code(classes: 'prop-type', [Component.text(type)]),
                      ]),
                      td(classes: 'cell-default', [
                        if (defaultValue != null)
                          code(classes: 'prop-default', [Component.text(defaultValue)])
                        else
                          span(classes: 'prop-empty', [Component.text('—')]),
                      ]),
                      td(classes: 'cell-desc', [
                        p([Component.text(description)]),
                      ]),
                    ]),
                ]),
              ]),
            ]),
          ]),
          div(classes: 'callout-grid', [
            const PropertyCallout(
              badge: 'Enum',
              title: 'CensorType',
              description: 'Choose .full to mask the entire matched term or .firstLetter to preserve the opening character (UTF-16 surrogate-pair safe).',
              codeSnippet: "filter.censor('Asshole', censorType: .firstLetter) // A******",
            ),
            const PropertyCallout(
              badge: 'Enum',
              title: 'CensorBleepType',
              description: 'Mask with .asterisk (*) or .random (case-preserving random letters). Also exposes mask(length, {random}) for standalone masks.',
              codeSnippet: "CensorBleepType.random.mask(6) // e.g. kqpymd",
            ),
            const PropertyCallout(
              badge: 'Utility',
              title: 'Language.wordsFor',
              description: 'Inspect any built-in dictionary list directly by ISO code, or enable every built-in language with Language.codes.',
              codeSnippet: 'final germanWords = Language.wordsFor(Language.de);',
            ),
            const PropertyCallout(
              badge: 'Flutter',
              title: 'TextFormField validator',
              description: 'Validate user input in forms or chat pipelines with zero external dependencies and synchronous regex checks.',
              codeSnippet: "validator: (v) => v != null && filter.containsProfanity(v)\n    ? 'Please avoid inappropriate language.'\n    : null,",
            ),
          ]),
        ],
      ),
    ]),
    footer(classes: 'site-footer content-width', [
      div(classes: 'footer-brand', [
        img(src: 'favicon.svg', alt: '', width: 22, height: 22),
        span([Component.text('dart_profanity')]),
      ]),
      p([
        Component.text('Built with '),
        a(href: 'https://jaspr.site/', [Component.text('Jaspr')]),
        Component.text('. Pure Dart, zero dependencies.'),
      ]),
      a(href: repositoryUrl, [Component.text('Source code')]),
    ]),
  ]);
}

/// A connected capability outcome card with a semantic tone indicator.
class const HighlightOutcome({
  required final String tone,
  required final String icon,
  required final String label,
  required final String condition,
  required final String description,
  super.key,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => article(classes: 'version-outcome $tone', [
    div(classes: 'outcome-line', attributes: const {'aria-hidden': 'true'}, [span([])]),
    p(classes: 'version-condition', [Component.text(condition)]),
    h3([Icon(icon), Component.text(label)]),
    p(classes: 'outcome-description', [Component.text(description)]),
  ]);
}

/// An informative helper card showcasing related enums, helpers, and usage patterns.
class const PropertyCallout({
  required final String badge,
  required final String title,
  required final String description,
  required final String codeSnippet,
  super.key,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => div(classes: 'property-callout', [
    div(classes: 'property-callout-header', [
      span(classes: 'callout-badge', [Component.text(badge)]),
      h4([Component.text(title)]),
    ]),
    p([Component.text(description)]),
    code(classes: 'callout-code', [Component.text(codeSnippet)]),
  ]);
}
