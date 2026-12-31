const escapeHtml = (str) =>
  str.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
const finePointer = window.matchMedia('(hover: hover) and (pointer: fine)');
const clamp = (value, min, max) => Math.min(max, Math.max(min, value));

/* ---------- Demand-Driven rAF Spring Manager (0% idle CPU) ---------- */
const springs = [];
let springRaf = 0;
let lastSpringTime = 0;

function stepSprings(now) {
  springRaf = 0;
  if (reducedMotion.matches) return;
  const dt = Math.min(0.05, Math.max(0.001, (now - lastSpringTime) * 0.001));
  lastSpringTime = now;

  let active = false;
  for (let i = 0; i < springs.length; i++) {
    const s = springs[i];
    if (!s.dirty) continue;
    const factor = 1 - Math.exp(-dt * s.stiffness);
    const next = s.value + (s.target - s.value) * factor;
    if (Math.abs(s.target - next) < 0.001) {
      s.value = s.target;
      s.dirty = false;
    } else {
      s.value = next;
      active = true;
    }
    s.apply(s.value);
  }

  if (active) {
    springRaf = requestAnimationFrame(stepSprings);
  }
}

function createSpring(initial, stiffness, apply) {
  const s = { value: initial, target: initial, stiffness, apply, dirty: false };
  springs.push(s);
  return (next) => {
    if (reducedMotion.matches) {
      s.value = next;
      s.target = next;
      s.dirty = false;
      apply(next);
      return;
    }
    if (Math.abs(next - s.target) < 0.0005 && !s.dirty) return;
    s.target = next;
    s.dirty = true;
    if (!springRaf) {
      lastSpringTime = performance.now();
      springRaf = requestAnimationFrame(stepSprings);
    }
  };
}

/* ---------- Dart Syntax Highlighting ---------- */
const dartTokenRegex = new RegExp(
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

function highlightDart(source) {
  let lastIndex = 0;
  let html = '';
  let lastNonWhitespaceToken = '';

  for (const match of source.matchAll(dartTokenRegex)) {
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

/* ---------- Code Blocks: Syntax Highlighting + Copy Morph ---------- */
const codeSources = new WeakMap();

document.querySelectorAll('.docs-code-block').forEach((block) => {
  const copyBtn = block.querySelector('.copy-code-btn');
  const actionsWrap = block.querySelector('.docs-code-actions');
  const headerEl = block.querySelector('.docs-code-header');
  const codeEl = block.querySelector('code');
  if (!codeEl) return;

  codeSources.set(block, codeEl.textContent);

  if (copyBtn && navigator.clipboard) {
    let timer;
    copyBtn.hidden = false;
    copyBtn.addEventListener('click', async () => {
      clearTimeout(timer);
      const currentRaw = codeSources.get(block) ?? codeEl.textContent;
      try {
        await navigator.clipboard.writeText(currentRaw);
        copyBtn.classList.add('copied');
        actionsWrap?.classList.add('is-copied');
        if (headerEl) {
          headerEl.classList.remove('is-copied');
          void headerEl.offsetWidth;
          headerEl.classList.add('is-copied');
        }
        copyBtn.setAttribute('aria-label', 'Code snippet copied');
        copyBtn.setAttribute('title', 'Copied!');
      } catch {
        // Ignore clipboard permission errors
      }
      timer = setTimeout(() => {
        copyBtn.classList.remove('copied');
        actionsWrap?.classList.remove('is-copied');
        headerEl?.classList.remove('is-copied');
        copyBtn.setAttribute('aria-label', 'Copy code snippet');
        copyBtn.setAttribute('title', 'Copy code');
      }, 2000);
    });
  }

  if (codeEl.classList.contains('lang-dart')) {
    codeEl.innerHTML = highlightDart(codeSources.get(block));
  }
});

/* ---------- Inline Install Pill Copy ---------- */
document.querySelectorAll('[data-copy-text]').forEach((btn) => {
  if (!navigator.clipboard) return;
  let timer;
  btn.addEventListener('click', async () => {
    clearTimeout(timer);
    try {
      await navigator.clipboard.writeText(btn.dataset.copyText || '');
      btn.classList.add('copied');
    } catch {
      // Ignore clipboard permission errors
    }
    timer = setTimeout(() => btn.classList.remove('copied'), 1900);
  });
});

/* ---------- Hero Live API Showcase ---------- */
function initRedactionDemo() {
  const demo = document.querySelector('[data-redaction-demo]');
  if (!demo) return;
  const codeEl = demo.querySelector('[data-redaction-code]');
  const resultEl = demo.querySelector('[data-redaction-result]');
  const modeButtons = Array.from(demo.querySelectorAll('[data-redaction-mode]'));
  if (!codeEl || !resultEl || !modeButtons.length) return;

  const upperChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  const scrambleChars = '*#!?@$%';

  const makeRandomMask = (len) => {
    let out = '';
    for (let i = 0; i < len; i++) {
      out += upperChars[Math.floor(Math.random() * upperChars.length)];
    }
    return out;
  };

  const cases = {
    full: {
      code: "filter.censor('Hello, fucker!');",
      prefix: 'Hello, ',
      masked: () => '******',
      suffix: '!',
    },
    firstLetter: {
      code: "filter.censor('🖕bitch', censorType: .firstLetter);",
      prefix: '🖕',
      masked: () => 'b****',
      suffix: '',
    },
    random: {
      code: "filter.censor('FUCKER', bleepType: .random);",
      prefix: '',
      masked: () => makeRandomMask(6),
      suffix: '',
    },
  };
  const modeOrder = ['full', 'firstLetter', 'random'];

  let currentMode = 'full';
  let scrambleRaf = 0;
  let cycleTimer = 0;
  let demoVisible = true;

  codeEl.innerHTML = highlightDart(cases.full.code);

  function applyMode(mode, animate = true) {
    const preset = cases[mode];
    if (!preset) return;
    currentMode = mode;

    modeButtons.forEach((btn) => {
      const active = btn.dataset.redactionMode === mode;
      btn.classList.toggle('is-active', active);
      btn.setAttribute('aria-pressed', String(active));
    });

    codeEl.innerHTML = highlightDart(preset.code);
    const targetMask = preset.masked();

    cancelAnimationFrame(scrambleRaf);
    if (!animate || reducedMotion.matches) {
      resultEl.textContent = `${preset.prefix}${targetMask}${preset.suffix}`;
      resultEl.classList.remove('is-scanning');
      return;
    }

    const duration = 360;
    const start = performance.now();
    const pool = mode === 'random' ? upperChars : scrambleChars;
    resultEl.classList.add('is-scanning');

    const frame = (now) => {
      const t = clamp((now - start) / duration, 0, 1);
      const settled = Math.floor(t * targetMask.length);
      let mid = '';
      for (let i = 0; i < targetMask.length; i++) {
        if (i < settled || (targetMask[i] === 'b' && mode === 'firstLetter' && i === 0)) {
          mid += targetMask[i];
        } else {
          mid += pool[Math.floor(Math.random() * pool.length)];
        }
      }
      resultEl.textContent = `${preset.prefix}${mid}${preset.suffix}`;
      if (t < 1) {
        scrambleRaf = requestAnimationFrame(frame);
      } else {
        resultEl.textContent = `${preset.prefix}${targetMask}${preset.suffix}`;
        resultEl.classList.remove('is-scanning');
      }
    };
    scrambleRaf = requestAnimationFrame(frame);
  }

  function scheduleCycle() {
    clearInterval(cycleTimer);
    if (reducedMotion.matches || !demoVisible || document.hidden) return;
    cycleTimer = setInterval(() => {
      const nextIdx = (modeOrder.indexOf(currentMode) + 1) % modeOrder.length;
      applyMode(modeOrder[nextIdx], true);
    }, 3800);
  }

  modeButtons.forEach((btn) => {
    btn.addEventListener('click', () => {
      applyMode(btn.dataset.redactionMode || 'full', true);
      scheduleCycle();
    });
  });

  if ('IntersectionObserver' in window) {
    new IntersectionObserver((entries) => {
      demoVisible = entries.some((entry) => entry.isIntersecting);
      scheduleCycle();
    }).observe(demo);
  }

  document.addEventListener('visibilitychange', scheduleCycle);
  reducedMotion.addEventListener('change', scheduleCycle);
  scheduleCycle();
}

initRedactionDemo();

/* ---------- Quick Start Example Switcher ---------- */
function initExampleTabs() {
  const tabs = Array.from(document.querySelectorAll('[data-example-tab]'));
  const block = document.querySelector('[data-code-id="quickstart-code"]');
  const codeEl = block?.querySelector('code');
  if (!tabs.length || !block || !codeEl) return;

  const snippets = {
    basic: `import 'package:dart_profanity/dart_profanity.dart';

final filter = Profanity();

filter.containsProfanity('You are an aSShole.'); // true
filter.censor('Hello, fucker!'); // Hello, ******!`,
    masking: `import 'package:dart_profanity/dart_profanity.dart';

final filter = Profanity();

filter.censor('🖕bitch', censorType: .firstLetter); // 🖕b****
filter.censor('FUCKER', bleepType: .random); // e.g. KQPYMD
filter.censor('damn', bleepType: .mask(3)); // ***`,
    multilang: `import 'package:dart_profanity/dart_profanity.dart';

// Enable all 8 built-in languages at once
final filter = Profanity(languages: Language.codes);

filter.containsProfanity('Merhaba orospu!'); // true
filter.censor('Du Arschloch!'); // Du *********!`,
  };

  tabs.forEach((tab) => {
    tab.addEventListener('click', () => {
      const key = tab.dataset.exampleTab || 'basic';
      const source = snippets[key];
      if (!source) return;

      tabs.forEach((other) => {
        const active = other === tab;
        other.classList.toggle('is-active', active);
        other.setAttribute('aria-selected', String(active));
      });

      codeSources.set(block, source);
      codeEl.innerHTML = highlightDart(source);
      block.classList.remove('is-updated');
      void block.offsetWidth;
      block.classList.add('is-updated');
    });
  });
}

initExampleTabs();

/* ---------- Languages 4x2 Switcher + Inline Copy ---------- */
function initLanguageSwitcher() {
  const chips = Array.from(document.querySelectorAll('[data-lang-chip]'));
  const preview = document.querySelector('[data-lang-preview]');
  const codeEl = preview?.querySelector('[data-lang-preview-code]');
  const copyBtn = preview?.querySelector('[data-copy-target="lang-preview"]');
  if (!chips.length || !preview || !codeEl) return;

  const varNames = {
    en: 'englishWords',
    de: 'germanWords',
    es: 'spanishWords',
    fr: 'frenchWords',
    it: 'italianWords',
    nl: 'dutchWords',
    pt: 'portugueseWords',
    tr: 'turkishWords',
  };

  let currentSnippet = codeEl.textContent;
  codeEl.innerHTML = highlightDart(currentSnippet);

  chips.forEach((chip) => {
    chip.addEventListener('click', () => {
      const code = chip.dataset.langChip || 'de';
      const varName = varNames[code] || 'words';

      chips.forEach((other) => {
        const active = other === chip;
        other.classList.toggle('is-active', active);
        other.setAttribute('aria-pressed', String(active));
      });

      currentSnippet = `final ${varName} = Language.wordsFor(Language.${code});`;
      codeEl.innerHTML = highlightDart(currentSnippet);
      preview.classList.remove('is-updated');
      void preview.offsetWidth;
      preview.classList.add('is-updated');
    });
  });

  if (copyBtn && navigator.clipboard) {
    let timer;
    copyBtn.hidden = false;
    copyBtn.addEventListener('click', async () => {
      clearTimeout(timer);
      try {
        await navigator.clipboard.writeText(currentSnippet);
        copyBtn.classList.add('copied');
      } catch {
        // Ignore clipboard permission errors
      }
      timer = setTimeout(() => copyBtn.classList.remove('copied'), 1900);
    });
  }
}

initLanguageSwitcher();

/* ---------- Tabbed Compact API Reference ---------- */
function initApiTabs() {
  const wrap = document.querySelector('[data-api-tabs]');
  const indicator = document.querySelector('[data-api-indicator]');
  const tabs = Array.from(document.querySelectorAll('[data-api-tab]'));
  const panels = Array.from(document.querySelectorAll('[data-api-panel]'));
  if (!wrap || !indicator || !tabs.length || !panels.length) return;

  document.documentElement.classList.add('api-tabs-ready');

  function updateIndicator() {
    const active = tabs.find((t) => t.classList.contains('is-active'));
    if (!active || active.offsetWidth === 0) {
      indicator.classList.remove('is-visible');
      return;
    }
    indicator.style.setProperty('--tab-x', `${active.offsetLeft}px`);
    indicator.style.setProperty('--tab-w', `${active.offsetWidth}px`);
    indicator.classList.add('is-visible');
  }

  tabs.forEach((tab) => {
    tab.addEventListener('click', () => {
      const target = tab.dataset.apiTab;
      tabs.forEach((other) => {
        const active = other === tab;
        other.classList.toggle('is-active', active);
        other.setAttribute('aria-selected', String(active));
      });
      panels.forEach((panel) => {
        panel.classList.toggle('is-active', panel.dataset.apiPanel === target);
      });
      updateIndicator();
    });
  });

  requestAnimationFrame(updateIndicator);
  document.fonts?.ready.then(updateIndicator);
  window.addEventListener('resize', updateIndicator);
}

initApiTabs();

/* ---------- Scroll Progress, Topbar Elevation & Gliding Nav Indicator ---------- */
function initScrollChromeAndSpy() {
  const topbar = document.querySelector('.docs-topbar');
  const indicator = document.querySelector('[data-nav-indicator]');
  const navLinksWrap = document.querySelector('[data-nav-links]');
  const navLinks = Array.from(document.querySelectorAll('[data-nav-target]'));
  const targets = navLinks
    .map((link) => document.getElementById(link.dataset.navTarget || ''))
    .filter(Boolean);

  let activeId = '';

  function updateNavIndicator() {
    if (!indicator || !navLinksWrap) return;
    const activeLink = navLinks.find((link) => link.classList.contains('is-active'));
    if (!activeLink || getComputedStyle(navLinksWrap).display === 'none' || activeLink.offsetWidth === 0) {
      indicator.classList.remove('is-visible');
      return;
    }
    indicator.style.setProperty('--ind-x', `${activeLink.offsetLeft}px`);
    indicator.style.setProperty('--ind-w', `${activeLink.offsetWidth}px`);
    indicator.classList.add('is-visible');
  }

  function setActive(id) {
    if (id === activeId) return;
    activeId = id;
    navLinks.forEach((link) => {
      const active = link.dataset.navTarget === id;
      link.classList.toggle('is-active', active);
      if (active) link.setAttribute('aria-current', 'location');
      else link.removeAttribute('aria-current');
    });
    updateNavIndicator();
  }

  function updateScroll() {
    const maxScroll = Math.max(1, document.documentElement.scrollHeight - window.innerHeight);
    const progress = clamp(window.scrollY / maxScroll, 0, 1);
    document.documentElement.style.setProperty('--scroll-progress', progress.toFixed(4));
    if (topbar) topbar.dataset.scrolled = window.scrollY > 12 ? 'true' : 'false';

    if (!targets.length) return;
    const atBottom = window.scrollY + window.innerHeight >= document.documentElement.scrollHeight - 24;
    if (atBottom) {
      setActive(targets[targets.length - 1].id);
      return;
    }
    const focalY = (topbar?.offsetHeight || 60) + 140;
    let current = '';
    for (const el of targets) {
      if (el.getBoundingClientRect().top <= focalY) {
        current = el.id;
      }
    }
    setActive(current);
  }

  let raf = 0;
  const schedule = () => {
    if (!raf) {
      raf = requestAnimationFrame(() => {
        raf = 0;
        updateScroll();
      });
    }
  };

  updateScroll();
  document.fonts?.ready.then(updateNavIndicator);
  window.addEventListener('scroll', schedule, { passive: true });
  window.addEventListener('resize', () => {
    schedule();
    updateNavIndicator();
  });
}

initScrollChromeAndSpy();

/* ---------- Kinetic Scroll Reveals ---------- */
if (!reducedMotion.matches && 'IntersectionObserver' in window) {
  document.documentElement.classList.add('motion-ready');
  const revealObserver = new IntersectionObserver(
    (entries, observer) => {
      entries.forEach(({ target, isIntersecting }) => {
        if (isIntersecting) {
          target.classList.add('is-visible');
          observer.unobserve(target);
        }
      });
    },
    { threshold: 0.12, rootMargin: '0px 0px -24px 0px' },
  );
  document.querySelectorAll('[data-reveal]').forEach((el) => revealObserver.observe(el));
}

/* ---------- Fine-Pointer Spotlight & Magnetic Controls ---------- */
if (!reducedMotion.matches && finePointer.matches) {
  document.querySelectorAll('[data-spotlight]').forEach((card) => {
    card.addEventListener('pointermove', (event) => {
      const rect = card.getBoundingClientRect();
      card.style.setProperty('--spot-x', `${(event.clientX - rect.left).toFixed(0)}px`);
      card.style.setProperty('--spot-y', `${(event.clientY - rect.top).toFixed(0)}px`);
      card.style.setProperty('--spot-opacity', '1');
    }, { passive: true });
    card.addEventListener('pointerleave', () => {
      card.style.setProperty('--spot-opacity', '0');
    });
  });

  document.querySelectorAll('[data-magnetic]').forEach((el) => {
    const mx = createSpring(0, 14, (v) => el.style.setProperty('--mag-x', `${v.toFixed(2)}px`));
    const my = createSpring(0, 14, (v) => el.style.setProperty('--mag-y', `${v.toFixed(2)}px`));
    el.addEventListener('pointermove', (event) => {
      const rect = el.getBoundingClientRect();
      const dx = ((event.clientX - rect.left) / Math.max(1, rect.width) - 0.5) * 8;
      const dy = ((event.clientY - rect.top) / Math.max(1, rect.height) - 0.5) * 6;
      mx(clamp(dx, -4, 4));
      my(clamp(dy, -3, 3));
    }, { passive: true });
    el.addEventListener('pointerleave', () => {
      mx(0);
      my(0);
    });
  });
}

/* ---------- WebGL Ribbed Glass Wave (Cobalt → Periwinkle → Cream → Cyan → Mint) ---------- */
const VERTEX_SHADER_SRC = `
  attribute vec2 a_pos;
  void main() {
    gl_Position = vec4(a_pos, 0.0, 1.0);
  }
`;

const FRAGMENT_SHADER_SRC = `
  precision highp float;

  uniform vec2 u_resolution;
  uniform float u_dpr;
  uniform float u_time;
  uniform vec2 u_pointer;
  uniform float u_pointer_active;
  uniform float u_scroll;

  const float TAU = 6.28318530718;
  const float PI = 3.14159265359;
  const float RIB_WIDTH = 60.0;

  float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
  }

  float ribbonField(vec2 p, float time, float scrollShift) {
    float bigWave = 0.048 * sin(p.x * 4.8 - time * (TAU / 9.0));
    float smallWave = 0.016 * sin(p.x * 11.4 + time * (TAU / 4.2) + 1.1);
    float centerY = 0.72 - scrollShift * 0.08 - 0.035 * (p.x - 0.5) + bigWave + smallWave;
    float bandHeight = 0.42;
    return (p.y - (centerY - bandHeight * 0.5)) / bandHeight;
  }

  vec3 sampleOklab(float t) {
    vec3 c = vec3(0.136984, 0.001878, -0.015746);
    c = mix(c, vec3(0.521657, -0.020936, -0.265707), smoothstep(0.00, 0.22, t));
    c = mix(c, vec3(0.690130, -0.008656, -0.161717), smoothstep(0.22, 0.44, t));
    c = mix(c, vec3(0.976900, 0.004705, 0.017968), smoothstep(0.44, 0.60, t));
    c = mix(c, vec3(0.827586, -0.064668, -0.077943), smoothstep(0.60, 0.76, t));
    c = mix(c, vec3(0.852532, -0.118208, 0.039244), smoothstep(0.76, 0.89, t));
    c = mix(c, vec3(0.136984, 0.001878, -0.015746), smoothstep(0.89, 1.00, t));
    return c;
  }

  vec3 oklabToLinearSrgb(vec3 lab) {
    float l_ = lab.x + 0.3963377774 * lab.y + 0.2158037573 * lab.z;
    float m_ = lab.x - 0.1055613458 * lab.y - 0.0638541728 * lab.z;
    float s_ = lab.x - 0.0894841775 * lab.y - 1.2914855480 * lab.z;

    float l = l_ * l_ * l_;
    float m = m_ * m_ * m_;
    float s = s_ * s_ * s_;

    return vec3(
      +4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
      -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
      -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    );
  }

  vec3 linearToSrgb(vec3 c) {
    vec3 clamped = max(c, vec3(0.0));
    vec3 lo = clamped * 12.92;
    vec3 hi = 1.055 * pow(clamped, vec3(1.0 / 2.4)) - 0.055;
    return mix(lo, hi, step(vec3(0.0031308), clamped));
  }

  void main() {
    vec2 cssSize = u_resolution / u_dpr;
    vec2 cssPos = vec2(gl_FragCoord.x, u_resolution.y - gl_FragCoord.y) / u_dpr;
    vec2 uv = cssPos / cssSize;

    float ribIndex = floor(cssPos.x / RIB_WIDTH);
    float ribLocal = fract(cssPos.x / RIB_WIDTH);
    float ribCenterX = (ribIndex + 0.5) * RIB_WIDTH;
    float centered = ribLocal - 0.5;

    float pDist = abs(uv.x - u_pointer.x);
    float pInfluence = exp(-pDist * pDist * 26.0) * u_pointer_active;
    float lens = centered * (2.35 + pInfluence * 0.45) + 0.18 * sin(centered * PI);
    float sampleU = (ribCenterX + lens * RIB_WIDTH) / cssSize.x;

    float s = ribbonField(vec2(sampleU, uv.y), u_time, u_scroll);
    float slant = centered * 0.22 + 0.04 * sin(centered * PI) + pInfluence * (u_pointer.y - 0.5) * 0.08;
    float t = clamp(s + slant, 0.0, 1.0);

    vec3 lab = sampleOklab(t);
    vec3 col = clamp(oklabToLinearSrgb(lab), 0.0, 1.0);

    float glow = smoothstep(0.0, 0.14, t) * (1.0 - smoothstep(0.86, 1.0, t));
    float leftEdge = exp(-ribLocal * 26.0);
    float leftSheen = exp(-ribLocal * 7.0);
    float rightShadow = smoothstep(0.45, 1.0, ribLocal);
    float seamGroove = smoothstep(0.955, 1.0, ribLocal);

    float shade = 1.0 - rightShadow * (0.28 + 0.16 * glow) - seamGroove * 0.18;
    col *= shade;

    vec3 edgeTint = mix(vec3(0.68, 0.78, 1.0), vec3(0.78, 0.96, 0.91), smoothstep(0.40, 0.82, t));
    float edgeBoost = 1.0 + pInfluence * 0.9;
    col += edgeTint * edgeBoost * (leftEdge * (0.018 + 0.11 * glow) + leftSheen * (0.004 + 0.024 * glow));

    vec3 srgb = linearToSrgb(col);
    float dither = (hash12(gl_FragCoord.xy) - 0.5) / 255.0;
    srgb = clamp(srgb + dither, 0.0, 1.0);

    gl_FragColor = vec4(srgb, 1.0);
  }
`;

function compileShader(gl, type, source) {
  const shader = gl.createShader(type);
  if (!shader) return null;
  gl.shaderSource(shader, source);
  gl.compileShader(shader);
  if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) {
    console.warn('Ribbed glass shader compile error:', gl.getShaderInfoLog(shader));
    gl.deleteShader(shader);
    return null;
  }
  return shader;
}

function initRibbedGlass() {
  const canvas = document.getElementById('ribbed-glass-canvas');
  if (!canvas) return;
  const container = canvas.closest('.hero-stage') || canvas.parentElement;
  if (!container) return;

  const gl = canvas.getContext('webgl', {
    alpha: false,
    antialias: false,
    depth: false,
    stencil: false,
    preserveDrawingBuffer: false,
  });
  if (!gl) {
    canvas.hidden = true;
    return;
  }

  const vs = compileShader(gl, gl.VERTEX_SHADER, VERTEX_SHADER_SRC);
  const fs = compileShader(gl, gl.FRAGMENT_SHADER, FRAGMENT_SHADER_SRC);
  if (!vs || !fs) {
    canvas.hidden = true;
    return;
  }

  const program = gl.createProgram();
  gl.attachShader(program, vs);
  gl.attachShader(program, fs);
  gl.linkProgram(program);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
    console.warn('Ribbed glass program link error:', gl.getProgramInfoLog(program));
    canvas.hidden = true;
    return;
  }

  gl.useProgram(program);

  const buffer = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
  gl.bufferData(
    gl.ARRAY_BUFFER,
    new Float32Array([-1, -1, 1, -1, -1, 1, -1, 1, 1, -1, 1, 1]),
    gl.STATIC_DRAW,
  );

  const posLoc = gl.getAttribLocation(program, 'a_pos');
  gl.enableVertexAttribArray(posLoc);
  gl.vertexAttribPointer(posLoc, 2, gl.FLOAT, false, 0, 0);

  const resLoc = gl.getUniformLocation(program, 'u_resolution');
  const dprLoc = gl.getUniformLocation(program, 'u_dpr');
  const timeLoc = gl.getUniformLocation(program, 'u_time');
  const pointerLoc = gl.getUniformLocation(program, 'u_pointer');
  const pointerActiveLoc = gl.getUniformLocation(program, 'u_pointer_active');
  const scrollLoc = gl.getUniformLocation(program, 'u_scroll');

  let rafId = 0;
  let isVisible = true;
  let elapsed = 2.0;
  let lastFrameTime = performance.now();
  let pointerX = 0.5;
  let pointerY = 0.5;
  let targetPointerX = 0.5;
  let targetPointerY = 0.5;
  let pointerActive = 0;
  let targetPointerActive = 0;
  let scrollShift = 0;
  let targetScrollShift = 0;

  function resize() {
    const rect = container.getBoundingClientRect();
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const width = Math.max(1, Math.round(rect.width * dpr));
    const height = Math.max(1, Math.round(rect.height * dpr));
    if (canvas.width !== width || canvas.height !== height) {
      canvas.width = width;
      canvas.height = height;
      gl.viewport(0, 0, width, height);
    }
    gl.uniform2f(resLoc, width, height);
    gl.uniform1f(dprLoc, dpr);
  }

  function render(timeSeconds) {
    gl.uniform1f(timeLoc, timeSeconds);
    gl.uniform2f(pointerLoc, pointerX, pointerY);
    gl.uniform1f(pointerActiveLoc, pointerActive);
    gl.uniform1f(scrollLoc, scrollShift);
    gl.drawArrays(gl.TRIANGLES, 0, 6);
  }

  function tick(now) {
    rafId = 0;
    if (!isVisible || reducedMotion.matches || document.hidden) return;
    const dt = Math.min(0.1, (now - lastFrameTime) * 0.001);
    lastFrameTime = now;
    elapsed += dt;

    const pEase = 1 - Math.exp(-dt * 6.5);
    pointerX += (targetPointerX - pointerX) * pEase;
    pointerY += (targetPointerY - pointerY) * pEase;
    pointerActive += (targetPointerActive - pointerActive) * pEase;
    scrollShift += (targetScrollShift - scrollShift) * (1 - Math.exp(-dt * 7.0));

    render(elapsed);
    rafId = requestAnimationFrame(tick);
  }

  function schedule() {
    if (!rafId && isVisible && !reducedMotion.matches && !document.hidden) {
      lastFrameTime = performance.now();
      rafId = requestAnimationFrame(tick);
    }
  }

  if (finePointer.matches) {
    container.addEventListener('pointermove', (event) => {
      if (reducedMotion.matches) return;
      const rect = container.getBoundingClientRect();
      targetPointerX = clamp((event.clientX - rect.left) / Math.max(1, rect.width), 0, 1);
      targetPointerY = clamp((event.clientY - rect.top) / Math.max(1, rect.height), 0, 1);
      targetPointerActive = 1;
    }, { passive: true });
    container.addEventListener('pointerleave', () => {
      targetPointerActive = 0;
    });
  }

  window.addEventListener('scroll', () => {
    targetScrollShift = clamp(window.scrollY / Math.max(1, container.offsetHeight), 0, 1);
  }, { passive: true });

  resize();
  render(elapsed);

  new ResizeObserver(() => {
    resize();
    render(reducedMotion.matches ? 2.0 : elapsed);
  }).observe(container);

  new IntersectionObserver((entries) => {
    isVisible = entries.some((entry) => entry.isIntersecting);
    if (isVisible) schedule();
  }).observe(container);

  document.addEventListener('visibilitychange', () => {
    if (document.hidden && rafId) {
      cancelAnimationFrame(rafId);
      rafId = 0;
    } else {
      schedule();
    }
  });

  reducedMotion.addEventListener('change', () => {
    if (reducedMotion.matches) {
      if (rafId) {
        cancelAnimationFrame(rafId);
        rafId = 0;
      }
      pointerActive = 0;
      scrollShift = 0;
      render(2.0);
    } else {
      schedule();
    }
  });

  schedule();
}

initRibbedGlass();
