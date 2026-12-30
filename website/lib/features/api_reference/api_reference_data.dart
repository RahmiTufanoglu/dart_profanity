class const ApiMember({
  required final String name,
  required final String type,
  required final String description,
  final String? defaultValue,
});

class const ApiCallout({
  required final String badge,
  required final String title,
  required final String description,
  required final String codeSnippet,
});

const profanityMembers = <ApiMember>[
  ApiMember(
    name: 'Profanity({languages})',
    type: 'List<String>',
    defaultValue: 'const [Language.en]',
    description:
        'Builds a reusable filter for the selected language codes. Deduplicates words and compiles the regex once; '
        'unknown codes are ignored.',
  ),
  ApiMember(
    name: 'containsProfanity(text)',
    type: 'bool',
    description:
        'Returns true if text contains any term from the active dictionaries '
        '(false for empty input or an empty dictionary).',
  ),
  ApiMember(
    name: 'censor(text, {bleepType, censorType})',
    type: 'String',
    defaultValue: '.asterisk, .full',
    description:
        'Masks all detected profanity while preserving punctuation, whitespace, original casing, '
        'and UTF-16 emoji surrogate pairs.',
  ),
];

const apiCallouts = <ApiCallout>[
  ApiCallout(
    badge: 'Enum',
    title: 'CensorType',
    description:
        'Choose .full to mask the entire matched term or .firstLetter to preserve the opening character '
        '(UTF-16 surrogate-pair safe).',
    codeSnippet: "filter.censor('Asshole', censorType: .firstLetter) // A******",
  ),
  ApiCallout(
    badge: 'Enum',
    title: 'CensorBleepType',
    description:
        'Mask with .asterisk (*) or .random (case-preserving random letters). '
        'Also exposes mask(length, {random}) for standalone masks.',
    codeSnippet: 'CensorBleepType.random.mask(6) // e.g. kqpymd',
  ),
  ApiCallout(
    badge: 'Utility',
    title: 'Language.wordsFor',
    description:
        'Inspect any built-in dictionary list directly by ISO code, '
        'or enable every built-in language with Language.codes.',
    codeSnippet: 'final germanWords = Language.wordsFor(Language.de);',
  ),
  ApiCallout(
    badge: 'Flutter',
    title: 'TextFormField validator',
    description:
        'Validate user input in forms or chat pipelines with zero external dependencies '
        'and synchronous regex checks.',
    codeSnippet:
        'validator: (v) => v != null && filter.containsProfanity(v)\n'
        "    ? 'Please avoid inappropriate language.'\n"
        '    : null,',
  ),
];
