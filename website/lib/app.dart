import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'components/code_card.dart';
import 'components/icon.dart';

const _repositoryUrl = 'https://github.com/RahmiTufanoglu/dart_profanity';
const _pubDevUrl = 'https://pub.dev/packages/dart_profanity';

const _profanityMembers = <({String name, String type, String? defaultValue, String description})>[
  (
    name: 'Profanity({languages})',
    type: 'List<String>',
    defaultValue: 'const [Language.en]',
    description: 'Builds a reusable filter for the selected language codes. Deduplicates words and compiles the regex once; unknown codes are ignored.',
  ),
  (
    name: 'containsProfanity(text)',
    type: 'bool',
    defaultValue: null,
    description: 'Returns true if text contains any term from the active dictionaries (false for empty input or an empty dictionary).',
  ),
  (
    name: 'censor(text, {bleepType, censorType})',
    type: 'String',
    defaultValue: '.asterisk, .full',
    description: 'Masks all detected profanity while preserving punctuation, whitespace, original casing, and UTF-16 emoji surrogate pairs.',
  ),
];

const _supportedLanguages = <String, String>{
  'en': 'English',
  'de': 'German',
  'es': 'Spanish',
  'fr': 'French',
  'it': 'Italian',
  'nl': 'Dutch',
  'pt': 'Portuguese',
  'tr': 'Turkish',
};

const _metaDivider = span(
  classes: 'meta-divider',
  attributes: {'aria-hidden': 'true'},
  [Component.text('/')],
);

enum _OutcomeTone { required, optional, current }

class const App({super.key}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => const Component.fragment([
    a(href: '#main', classes: 'skip-link', [Component.text('Skip to content')]),
    _Header(),
    main_(id: 'main', [
      _HeroSection(),
      _CapabilitiesSection(),
      _HowItWorksSection(),
      _LanguagesSection(),
      _ApiSection(),
    ]),
    _Footer(),
  ]);
}

class const _Header() extends StatelessComponent {
  @override
  Component build(BuildContext context) => const header(
    classes: 'site-header',
    [
      div(classes: 'nav-container', [
        a(
          href: './',
          classes: 'brand',
          attributes: {'aria-label': 'dart_profanity home'},
          [
            img(src: 'favicon.svg', alt: '', width: 28, height: 28),
            span([Component.text('dart_profanity')]),
          ],
        ),
        nav(
          attributes: {'aria-label': 'Main navigation'},
          [
            a(href: '#how-it-works', [Component.text('How it works')]),
            a(href: '#languages', [Component.text('Languages')]),
            a(href: '#api', [Component.text('API')]),
            a(
              href: _repositoryUrl,
              classes: 'github-link',
              attributes: {'aria-label': 'GitHub'},
              [
                Icon(.github),
                span([Component.text('GitHub')]),
              ],
            ),
          ],
        ),
      ]),
    ],
  );
}

class const _HeroSection() extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    classes: 'hero',
    attributes: {'aria-labelledby': 'hero-title'},
    [
      div(
        classes: 'mesh-gradient-container',
        attributes: {'aria-hidden': 'true'},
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
          Component.text(
            'Detect and censor profanity across 8 languages in two lines of code.',
          ),
          br(),
          Component.text(
            'Pure Dart, Unicode-safe, and ready for Flutter, CLI, and server.',
          ),
        ]),
        div(classes: 'hero-actions', [
          a(href: '#how-it-works', classes: 'button button-primary', [
            Component.text('Get started'),
          ]),
          a(href: _pubDevUrl, classes: 'button button-secondary', [
            Icon(.package),
            Component.text('View on pub.dev'),
          ]),
        ]),
        div(classes: 'install-command', [
          span(
            classes: 'terminal-prompt',
            attributes: {'aria-hidden': 'true'},
            [Component.text(r'$')],
          ),
          code(id: 'install-command', [
            Component.text('dart pub add dart_profanity'),
          ]),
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
        div(classes: 'hero-meta', [
          span([Component.text('Pure Dart')]),
          _metaDivider,
          span([Component.text('Zero dependencies')]),
          _metaDivider,
          span([Component.text('8 languages')]),
          _metaDivider,
          a(href: '$_repositoryUrl/blob/main/LICENSE', [
            Component.text('MIT licensed'),
          ]),
        ]),
      ]),
    ],
  );
}

class const _CapabilitiesSection() extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    classes: 'version-section content-width',
    attributes: {'aria-label': 'Core capabilities'},
    [
      div(classes: 'version-flow', [
        _HighlightOutcome(
          tone: .required,
          icon: .shield,
          label: 'Full masking',
          condition: 'CensorType.full (default)',
          description: 'Replaces the entire matched word with asterisks or case-preserving random letters — "Asshole" becomes "*******".',
        ),
        _HighlightOutcome(
          tone: .optional,
          icon: .sliders,
          label: 'First-letter hint',
          condition: 'CensorType.firstLetter',
          description: 'Keeps the opening character (including emoji surrogate pairs) intact while masking the rest — "Asshole" becomes "A******".',
        ),
        _HighlightOutcome(
          tone: .current,
          icon: .globe,
          label: 'Multi-language & smart',
          condition: '8 built-in dictionaries',
          description: 'Mix any languages in one filter. Longest-match-first matching, diacritic normalization, and formatting preserved.',
        ),
      ]),
    ],
  );
}

class const _HowItWorksSection() extends StatelessComponent {
  @override
  Component build(BuildContext context) => const section(
    id: 'how-it-works',
    classes: 'how-it-works content-width',
    attributes: {'aria-labelledby': 'how-it-works-title'},
    [
      div(classes: 'section-heading', [
        span(classes: 'eyebrow', [Component.text('HOW IT WORKS')]),
        h2(id: 'how-it-works-title', [
          Component.text('Two steps to clean user input.'),
        ]),
      ]),
      div(classes: 'code-grid', [
        CodeCard(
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
        CodeCard(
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
      _FooterTip(
        badge: 'Tip',
        children: [
          Component.text('Reuse a single '),
          code([Component.text('Profanity')]),
          Component.text(
            ' instance across your app — dictionaries are deduplicated and compiled once in the constructor.',
          ),
        ],
      ),
    ],
  );
}

class const _LanguagesSection() extends StatelessComponent {
  @override
  Component build(BuildContext context) => section(
    id: 'languages',
    classes: 'languages-section content-width',
    attributes: const {'aria-labelledby': 'languages-title'},
    [
      const div(classes: 'section-heading', [
        span(classes: 'eyebrow', [Component.text('BUILT-IN DICTIONARIES')]),
        h2(id: 'languages-title', [
          Component.text('8 languages out of the box.'),
        ]),
      ]),
      div(classes: 'language-grid', [
        for (final MapEntry(key: langCode, value: name) in _supportedLanguages.entries)
          div(classes: 'language-card', [
            div(classes: 'language-card-top', [
              span(classes: 'language-name', [Component.text(name)]),
              span(classes: 'language-iso', [
                Component.text(langCode.toUpperCase()),
              ]),
            ]),
            code(classes: 'language-constant', [
              Component.text('Language.$langCode'),
            ]),
          ]),
      ]),
      const _FooterTip(
        badge: 'Note',
        children: [
          Component.text('Pass '),
          code([Component.text('Language.codes')]),
          Component.text(
            ' to enable all 8 languages at once. Special characters like Turkish İ/ı, ş/ș, and ç are normalized automatically.',
          ),
        ],
      ),
    ],
  );
}

class const _ApiSection() extends StatelessComponent {
  @override
  Component build(BuildContext context) => section(
    id: 'api',
    classes: 'properties-section content-width',
    attributes: const {'aria-labelledby': 'api-title'},
    [
      const div(classes: 'section-heading', [
        span(classes: 'eyebrow', [Component.text('API REFERENCE')]),
        h2(id: 'api-title', [
          Component.text('Small surface. Complete control.'),
        ]),
      ]),
      div(classes: 'property-group', [
        const div(classes: 'property-group-header', [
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
            const thead([
              tr([
                th([Component.text('Member')]),
                th([Component.text('Type')]),
                th([Component.text('Default')]),
                th([Component.text('Description')]),
              ]),
            ]),
            tbody([
              for (final (:name, :type, :defaultValue, :description) in _profanityMembers)
                tr([
                  td(classes: 'cell-name', [
                    code(classes: 'prop-name', [Component.text(name)]),
                  ]),
                  td(classes: 'cell-type', [
                    code(classes: 'prop-type', [Component.text(type)]),
                  ]),
                  td(classes: 'cell-default', [
                    if (defaultValue != null)
                      code(classes: 'prop-default', [
                        Component.text(defaultValue),
                      ])
                    else
                      const span(classes: 'prop-empty', [Component.text('—')]),
                  ]),
                  td(classes: 'cell-desc', [
                    p([Component.text(description)]),
                  ]),
                ]),
            ]),
          ]),
        ]),
      ]),
      const div(classes: 'callout-grid', [
        _PropertyCallout(
          badge: 'Enum',
          title: 'CensorType',
          description: 'Choose .full to mask the entire matched term or .firstLetter to preserve the opening character (UTF-16 surrogate-pair safe).',
          codeSnippet: "filter.censor('Asshole', censorType: .firstLetter) // A******",
        ),
        _PropertyCallout(
          badge: 'Enum',
          title: 'CensorBleepType',
          description: 'Mask with .asterisk (*) or .random (case-preserving random letters). Also exposes mask(length, {random}) for standalone masks.',
          codeSnippet: 'CensorBleepType.random.mask(6) // e.g. kqpymd',
        ),
        _PropertyCallout(
          badge: 'Utility',
          title: 'Language.wordsFor',
          description: 'Inspect any built-in dictionary list directly by ISO code, or enable every built-in language with Language.codes.',
          codeSnippet: 'final germanWords = Language.wordsFor(Language.de);',
        ),
        _PropertyCallout(
          badge: 'Flutter',
          title: 'TextFormField validator',
          description: 'Validate user input in forms or chat pipelines with zero external dependencies and synchronous regex checks.',
          codeSnippet: "validator: (v) => v != null && filter.containsProfanity(v)\n    ? 'Please avoid inappropriate language.'\n    : null,",
        ),
      ]),
    ],
  );
}

class const _Footer() extends StatelessComponent {
  @override
  Component build(BuildContext context) => const footer(
    classes: 'site-footer content-width',
    [
      div(classes: 'footer-brand', [
        img(src: 'favicon.svg', alt: '', width: 22, height: 22),
        span([Component.text('dart_profanity')]),
      ]),
      p([
        Component.text('Built with '),
        a(href: 'https://jaspr.site/', [Component.text('Jaspr')]),
        Component.text('. Pure Dart, zero dependencies.'),
      ]),
      a(href: _repositoryUrl, [Component.text('Source code')]),
    ],
  );
}

class const _FooterTip({
  required final String badge,
  required final List<Component> children,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => div(classes: 'code-footer-tip', [
    span(classes: 'tip-badge', [Component.text(badge)]),
    span(children),
  ]);
}

class const _HighlightOutcome({
  required final _OutcomeTone tone,
  required final AppIcon icon,
  required final String label,
  required final String condition,
  required final String description,
}) extends StatelessComponent {
  @override
  Component build(BuildContext context) => article(
    classes: 'version-outcome ${tone.name}',
    [
      const div(
        classes: 'outcome-line',
        attributes: {'aria-hidden': 'true'},
        [span([])],
      ),
      p(classes: 'version-condition', [Component.text(condition)]),
      h3([Icon(icon), Component.text(label)]),
      p(classes: 'outcome-description', [Component.text(description)]),
    ],
  );
}

class const _PropertyCallout({
  required final String badge,
  required final String title,
  required final String description,
  required final String codeSnippet,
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
