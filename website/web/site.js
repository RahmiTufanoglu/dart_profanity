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

const escapeHtml = (str) =>
  str.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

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

document.querySelectorAll('.docs-code-block').forEach((block) => {
  const copyBtn = block.querySelector('.copy-code-btn');
  const codeEl = block.querySelector('code');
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
  if (codeEl.classList.contains('lang-dart')) {
    codeEl.innerHTML = highlightDart(rawSnippet);
  }
});

/* ---------- Mobile Sidebar Drawer ---------- */
function initDocsDrawer() {
  const sidebar = document.getElementById('docs-sidebar');
  const toggleBtn = document.getElementById('docs-menu-toggle');
  const closeBtn = document.getElementById('docs-menu-close');
  const backdrop = document.getElementById('docs-drawer-backdrop');
  if (!sidebar || !toggleBtn || !backdrop) return;

  function setOpen(open) {
    sidebar.classList.toggle('is-open', open);
    backdrop.hidden = !open;
    toggleBtn.setAttribute('aria-expanded', String(open));
  }

  toggleBtn.addEventListener('click', () => {
    setOpen(!sidebar.classList.contains('is-open'));
  });
  closeBtn?.addEventListener('click', () => setOpen(false));
  backdrop.addEventListener('click', () => setOpen(false));

  sidebar.querySelectorAll('.sidebar-link').forEach((link) => {
    link.addEventListener('click', () => setOpen(false));
  });

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && sidebar.classList.contains('is-open')) {
      setOpen(false);
    }
  });
}

initDocsDrawer();

/* ---------- Active Section Scroll-Spy ---------- */
function initScrollSpy() {
  const navLinks = Array.from(document.querySelectorAll('.sidebar-link, .toc-link'));
  const targets = Array.from(
    document.querySelectorAll(
      '#introduction, #installation, #quick-start, #censoring, #languages, #flutter, #api-profanity, #api-censor-type, #api-bleep-type, #api-language',
    ),
  );
  if (!targets.length || !navLinks.length) return;

  function setActive(id) {
    const hash = `#${id}`;
    navLinks.forEach((link) => {
      const active = link.getAttribute('href') === hash;
      link.classList.toggle('is-active', active);
      if (active) {
        link.setAttribute('aria-current', 'location');
      } else {
        link.removeAttribute('aria-current');
      }
    });
  }

  setActive(targets[0].id);

  if (typeof IntersectionObserver === 'undefined') return;
  const visible = new Set();

  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          visible.add(entry.target.id);
        } else {
          visible.delete(entry.target.id);
        }
      });
      const firstVisible = targets.find((el) => visible.has(el.id));
      if (firstVisible) {
        setActive(firstVisible.id);
      }
    },
    { rootMargin: '-72px 0px -60% 0px', threshold: 0 },
  );

  targets.forEach((target) => observer.observe(target));
}

initScrollSpy();

/* ---------- WebGL Ribbed Glass Complementary Ribbon ---------- */
const COMPLEMENTARY_HEX = [
  '#07080F',
  '#1F4BFF',
  '#FFF0DC',
  '#FF8F2B',
  '#E8382C',
  '#07080F',
];

function srgbToLinear(c) {
  return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
}

function hexToOklab(hex) {
  const n = parseInt(hex.slice(1), 16);
  const r = srgbToLinear(((n >> 16) & 255) / 255);
  const g = srgbToLinear(((n >> 8) & 255) / 255);
  const b = srgbToLinear((n & 255) / 255);
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return [
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  ];
}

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
  uniform vec3 u_stops[6];

  const float TAU = 6.28318530718;
  const float PI = 3.14159265359;
  const float RIB_WIDTH = 60.0;

  // Imperceptible static hash for anti-banding in dark regions (never flickers)
  float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
  }

  // Shape first: ribbon position (0 = top edge, 1 = bottom edge) across ~40% banner height
  float ribbonField(vec2 p, float time) {
    float bigWave = 0.052 * sin(p.x * 4.8 - time * (TAU / 9.0));
    float smallWave = 0.018 * sin(p.x * 11.4 + time * (TAU / 4.2) + 1.1);
    float centerY = 0.78 - 0.04 * (p.x - 0.5) + bigWave + smallWave;
    float bandHeight = 0.40;
    return (p.y - (centerY - bandHeight * 0.5)) / bandHeight;
  }

  // Sample complementary stop list in OKLab so the pale middle stays bright
  vec3 sampleOklab(float t) {
    vec3 c = u_stops[0];
    c = mix(c, u_stops[1], smoothstep(0.00, 0.20, t));
    c = mix(c, u_stops[2], smoothstep(0.20, 0.44, t));
    c = mix(c, u_stops[3], smoothstep(0.44, 0.64, t));
    c = mix(c, u_stops[4], smoothstep(0.64, 0.82, t));
    c = mix(c, u_stops[5], smoothstep(0.82, 1.00, t));
    return c;
  }

  // Exact OKLab -> Linear sRGB (Bjorn Ottosson)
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

    // 1. Ribbed glass geometry: 60px wide still vertical ribs
    float ribIndex = floor(cssPos.x / RIB_WIDTH);
    float ribLocal = fract(cssPos.x / RIB_WIDTH);
    float ribCenterX = (ribIndex + 0.5) * RIB_WIDTH;
    float centered = ribLocal - 0.5;

    // Squeeze a wider slice of the ribbon horizontally into each rib
    float lens = centered * 2.35 + 0.18 * sin(centered * PI);
    float sampleU = (ribCenterX + lens * RIB_WIDTH) / cssSize.x;

    // 2. Shape -> Surface modifies the single scalar position in the color list
    float s = ribbonField(vec2(sampleU, uv.y), u_time);
    float slant = centered * 0.22 + 0.04 * sin(centered * PI);
    float t = clamp(s + slant, 0.0, 1.0);

    // 3. Turn into color last (OKLab interpolation -> linear sRGB)
    vec3 lab = sampleOklab(t);
    vec3 col = clamp(oklabToLinearSrgb(lab), 0.0, 1.0);

    // Ribbed glass edge lighting: thin light on the left, soft shadow on the right
    float glow = smoothstep(0.0, 0.14, t) * (1.0 - smoothstep(0.86, 1.0, t));
    float leftEdge = exp(-ribLocal * 26.0);
    float leftSheen = exp(-ribLocal * 7.0);
    float rightShadow = smoothstep(0.45, 1.0, ribLocal);
    float seamGroove = smoothstep(0.955, 1.0, ribLocal);

    float shade = 1.0 - rightShadow * (0.28 + 0.16 * glow) - seamGroove * 0.18;
    col *= shade;

    vec3 edgeTint = mix(vec3(0.75, 0.80, 1.0), vec3(1.0, 0.94, 0.86), smoothstep(0.25, 0.72, t));
    col += edgeTint * (leftEdge * (0.018 + 0.11 * glow) + leftSheen * (0.004 + 0.024 * glow));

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
  const container = canvas.closest('.docs-banner') || canvas.parentElement;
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
  const stopsLoc = gl.getUniformLocation(program, 'u_stops[0]');

  const oklabStops = new Float32Array(COMPLEMENTARY_HEX.flatMap(hexToOklab));
  gl.uniform3fv(stopsLoc, oklabStops);

  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
  let rafId = 0;
  let isVisible = true;
  let elapsed = 2.0;
  let lastFrameTime = performance.now();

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
    gl.drawArrays(gl.TRIANGLES, 0, 6);
  }

  function tick(now) {
    rafId = 0;
    if (!isVisible || reducedMotion.matches) return;
    const dt = Math.min(0.1, (now - lastFrameTime) * 0.001);
    lastFrameTime = now;
    elapsed += dt;
    render(elapsed);
    rafId = requestAnimationFrame(tick);
  }

  function schedule() {
    if (!rafId && isVisible && !reducedMotion.matches) {
      lastFrameTime = performance.now();
      rafId = requestAnimationFrame(tick);
    }
  }

  resize();
  render(elapsed);

  if (typeof ResizeObserver !== 'undefined') {
    const resizeObserver = new ResizeObserver(() => {
      resize();
      render(reducedMotion.matches ? 2.0 : elapsed);
    });
    resizeObserver.observe(container);
  } else {
    window.addEventListener('resize', () => {
      resize();
      render(reducedMotion.matches ? 2.0 : elapsed);
    });
  }

  if (typeof IntersectionObserver !== 'undefined') {
    const visibilityObserver = new IntersectionObserver((entries) => {
      isVisible = entries.some((entry) => entry.isIntersecting);
      if (isVisible) schedule();
    });
    visibilityObserver.observe(container);
  }

  if (reducedMotion.addEventListener) {
    reducedMotion.addEventListener('change', () => {
      if (reducedMotion.matches) {
        if (rafId) {
          cancelAnimationFrame(rafId);
          rafId = 0;
        }
        render(2.0);
      } else {
        schedule();
      }
    });
  }

  schedule();
}

initRibbedGlass();
