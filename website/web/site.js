// Progressive enhancement: clipboard copy and Dart syntax highlighting.
function bindCopy(btn, getText, onSuccess, onReset, { onError, delay = 2000 } = {}) {
  if (!btn || !navigator.clipboard) return;
  let timer;
  btn.hidden = false;
  btn.addEventListener('click', async () => {
    clearTimeout(timer);
    try {
      await navigator.clipboard.writeText(getText());
      onSuccess();
    } catch {
      onError?.();
    }
    timer = setTimeout(onReset, delay);
  });
}

const cmdBtn = document.getElementById('copy-command');
const copyStatus = document.getElementById('copy-status');
bindCopy(
  cmdBtn,
  () => document.getElementById('install-command').textContent,
  () => {
    copyStatus.textContent = 'Copied to clipboard';
    cmdBtn.setAttribute('aria-label', 'Installation command copied');
  },
  () => {
    copyStatus.textContent = '';
    cmdBtn.setAttribute('aria-label', 'Copy installation command');
  },
  {
    delay: 3000,
    onError: () => {
      copyStatus.textContent = 'Select the command to copy it manually.';
    },
  },
);

const escapeHtml = (str) =>
  str.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

function highlightDart(source) {
  const tokenRegex = new RegExp(
    [
      '(?<comment>\\/\\/[^\\n]*|\\/\\*[\\s\\S]*?\\*\\/)',
      '(?<string>r?"""[\\s\\S]*?"""|r?\'\'\'[\\s\\S]*?\'\'\'|r?"(?:[^"\\\\\\n]|\\\\.)*"|r?\'(?:[^\'\\\\\\n]|\\\\.)*\')',
      '(?<number>\\b(?:0x[0-9a-fA-F]+|\\d+(?:\\.\\d+)?)\\b)',
      '(?<keyword>\\b(?:import|final|const|var|void|class|enum|switch|case|default|return|await|async|required|super|this|true|false|null|if|else|for|in|while|do|break|continue|try|catch|finally|throw|rethrow|as|is|new|show|hide|part|of|extension|mixin|with|implements|extends|typedef|late|get|set|yield)\\b)',
      '(?<param>\\b[a-z_][a-zA-Z0-9_]*(?=\\s*:(?!:)))',
      '(?<type>\\b(?:int|double|num|bool|dynamic|String|Object|Type|List|Map|Set|Future|Stream)\\b|\\b[A-Z][a-zA-Z0-9_]*\\b)',
      '(?<func>\\b[a-z_][a-zA-Z0-9_]*(?=\\s*(?:<[^>]+>)?\\())',
      '(?<ident>\\b[a-z_][a-zA-Z0-9_]*\\b)',
      '(?<op>=>|==|!=|<=|>=|&&|\\|\\||\\+\\+|--|\\+=|-=|\\*=|\\/=|\\?\\?|\\?\\.|[+\\-*/%=<>!&|^~?:])',
      '(?<punct>[();,\\[\\]{}.])',
    ].join('|'),
    'g',
  );

  let lastIndex = 0;
  let html = '';
  let lastNonWhitespaceToken = '';

  for (const match of source.matchAll(tokenRegex)) {
    if (match.index > lastIndex) {
      html += escapeHtml(source.slice(lastIndex, match.index));
    }
    lastIndex = match.index + match[0].length;

    const groups = match.groups;
    const group = Object.keys(groups).find((k) => groups[k]);
    const cls = group === 'ident'
      ? (lastNonWhitespaceToken === '.' ? 'hl-prop' : null)
      : `hl-${group}`;

    lastNonWhitespaceToken = match[0];
    const escaped = escapeHtml(match[0]);
    html += cls ? `<span class="${cls}">${escaped}</span>` : escaped;
  }

  return lastIndex < source.length ? html + escapeHtml(source.slice(lastIndex)) : html;
}

document.querySelectorAll('.code-card').forEach((card) => {
  const copyBtn = card.querySelector('.copy-code-btn');
  const codeEl = card.querySelector('code');
  if (!codeEl) return;
  const rawSnippet = codeEl.textContent;
  bindCopy(
    copyBtn,
    () => rawSnippet,
    () => {
      copyBtn.classList.add('copied');
      copyBtn.setAttribute('aria-label', 'Code snippet copied');
      copyBtn.setAttribute('title', 'Copied!');
    },
    () => {
      copyBtn.classList.remove('copied');
      copyBtn.setAttribute('aria-label', 'Copy code snippet');
      copyBtn.setAttribute('title', 'Copy code');
    },
  );
});

document.querySelectorAll('.code-card code, .callout-code').forEach((codeEl) => {
  codeEl.innerHTML = highlightDart(codeEl.textContent);
});
