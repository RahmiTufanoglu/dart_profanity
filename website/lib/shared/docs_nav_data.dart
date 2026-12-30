class const DocsNavItem({
  required final String label,
  required final String href,
});

class const DocsNavGroup({
  required final String title,
  required final List<DocsNavItem> items,
});

const docsNavGroups = <DocsNavGroup>[
  DocsNavGroup(
    title: 'Getting Started',
    items: [
      DocsNavItem(label: 'Introduction', href: '#introduction'),
      DocsNavItem(label: 'Installation', href: '#installation'),
      DocsNavItem(label: 'Quick Start', href: '#quick-start'),
    ],
  ),
  DocsNavGroup(
    title: 'Guides',
    items: [
      DocsNavItem(label: 'Censoring & Modes', href: '#censoring'),
      DocsNavItem(label: 'Languages', href: '#languages'),
      DocsNavItem(label: 'Flutter Integration', href: '#flutter'),
    ],
  ),
  DocsNavGroup(
    title: 'API Reference',
    items: [
      DocsNavItem(label: 'Profanity', href: '#api-profanity'),
      DocsNavItem(label: 'CensorType', href: '#api-censor-type'),
      DocsNavItem(label: 'CensorBleepType', href: '#api-bleep-type'),
      DocsNavItem(label: 'Language', href: '#api-language'),
    ],
  ),
];

const docsTocItems = <DocsNavItem>[
  DocsNavItem(label: 'Introduction', href: '#introduction'),
  DocsNavItem(label: 'Installation', href: '#installation'),
  DocsNavItem(label: 'Quick Start', href: '#quick-start'),
  DocsNavItem(label: 'Censoring & Modes', href: '#censoring'),
  DocsNavItem(label: 'Languages', href: '#languages'),
  DocsNavItem(label: 'Flutter Integration', href: '#flutter'),
  DocsNavItem(label: 'Profanity', href: '#api-profanity'),
  DocsNavItem(label: 'CensorType', href: '#api-censor-type'),
  DocsNavItem(label: 'CensorBleepType', href: '#api-bleep-type'),
  DocsNavItem(label: 'Language', href: '#api-language'),
];
