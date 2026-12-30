import '../../shared/icon.dart';

enum OutcomeTone { required, optional, current }

class const CapabilityHighlight({
  required final OutcomeTone tone,
  required final AppIcon icon,
  required final String label,
  required final String condition,
  required final String description,
});

const capabilityHighlights = <CapabilityHighlight>[
  CapabilityHighlight(
    tone: .required,
    icon: .shield,
    label: 'Full masking',
    condition: 'CensorType.full (default)',
    description:
        'Replaces the entire matched word with asterisks or case-preserving random letters — '
        '"Asshole" becomes "*******".',
  ),
  CapabilityHighlight(
    tone: .optional,
    icon: .sliders,
    label: 'First-letter hint',
    condition: 'CensorType.firstLetter',
    description:
        'Keeps the opening character (including emoji surrogate pairs) intact while masking the rest — '
        '"Asshole" becomes "A******".',
  ),
  CapabilityHighlight(
    tone: .current,
    icon: .globe,
    label: 'Multi-language & smart',
    condition: '8 built-in dictionaries',
    description:
        'Mix any languages in one filter. Longest-match-first matching, diacritic normalization, '
        'and formatting preserved.',
  ),
];
