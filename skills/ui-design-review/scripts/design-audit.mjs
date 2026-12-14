#!/usr/bin/env node
/**
 * design-audit.mjs — standalone, model-free interface audit.
 *
 * Opens a page in Chromium through Playwright, screenshots it across viewport
 * tiers, and runs heuristic checks for the most common interface defects:
 * horizontal overflow, unsized media (layout-shift risk), missing focus
 * indicators, undersized tap targets, missing accessible names, heading
 * structure, viewport and language declarations, console errors, and an
 * approximate text-contrast pass.
 *
 * Usage:
 *   node design-audit.mjs --url http://localhost:3000 [--out audit-output]
 *   node design-audit.mjs --file ./index.html [--out audit-output]
 *
 * Options:
 *   --url <address>     Page address to audit.
 *   --file <path>       Local file to audit instead of an address.
 *   --out <directory>   Output directory for reports and screenshots.
 *   --executable <path> Chromium binary to use.
 *
 * Notes:
 *   - Heuristic only. Pair with the procedure in SKILL.md, which also judges
 *     interaction flows, visual quality, and edge cases.
 *   - Contrast is approximate, computed against the nearest opaque background.
 *     Treat results as leads, never as a verdict.
 *   - Set PW_EXECUTABLE_PATH to force a specific Chromium binary when
 *     auto-detection fails.
 *   - Exits with status 2 when high-severity findings exist, so it can gate a
 *     pipeline. Status 1 indicates a launch or navigation failure.
 */
import { chromium } from 'playwright';
import { pathToFileURL } from 'node:url';
import { mkdir, writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';

const VIEWPORTS = [
  { name: 'mobile-360', width: 360, height: 800 },
  { name: 'mobile-390', width: 390, height: 844 },
  { name: 'tablet-768', width: 768, height: 1024 },
  { name: 'laptop-1024', width: 1024, height: 768 },
  { name: 'desktop-1440', width: 1440, height: 900 },
  { name: 'wide-1920', width: 1920, height: 1080 },
];

function parseArgs(argv) {
  const args = { out: 'audit-output' };
  for (let i = 2; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--url') args.url = argv[++i];
    else if (a === '--file') args.file = argv[++i];
    else if (a === '--out') args.out = argv[++i];
    else if (a === '--executable') args.executable = argv[++i];
  }
  if (!args.url && !args.file) {
    console.error('Provide --url <address> or --file <path>');
    process.exit(1);
  }
  return args;
}

// Runs inside the page. Returns structured findings for the current viewport.
function inPageChecks() {
  const findings = [];
  const push = (severity, check, message, detail) =>
    findings.push({ severity, check, message, detail });

  const vw = window.innerWidth;

  // 1. Horizontal overflow
  const docW = document.documentElement.scrollWidth;
  if (docW > vw + 1) {
    const wide = [...document.querySelectorAll('*')]
      .filter((el) => el.getBoundingClientRect().right > vw + 1)
      .slice(0, 5)
      .map((el) => el.tagName.toLowerCase() + (el.className && typeof el.className === 'string' ? '.' + el.className.trim().split(/\s+/)[0] : ''));
    push('high', 'horizontal-overflow', `Page is ${docW}px wide at ${vw}px viewport (horizontal scroll).`, wide.join(', '));
  }

  // 2. Unsized media (layout-shift risk) and missing alternative text
  const imgs = [...document.querySelectorAll('img')];
  const unsized = imgs.filter((im) => !im.getAttribute('width') || !im.getAttribute('height'));
  if (unsized.length) push('medium', 'unsized-media', `${unsized.length}/${imgs.length} <img> lack width/height (layout-shift risk).`);
  const noAlt = imgs.filter((im) => im.getAttribute('alt') === null);
  if (noAlt.length) push('high', 'img-alt', `${noAlt.length} <img> missing alt attribute.`);

  // 3. Tap targets (mobile only)
  if (vw <= 480) {
    const small = [...document.querySelectorAll('a,button,[role=button],input,select')]
      .filter((el) => { const r = el.getBoundingClientRect(); return r.width > 0 && r.height > 0 && (r.width < 44 || r.height < 44); });
    if (small.length) push('medium', 'tap-target', `${small.length} interactive targets < 44x44px on mobile.`);
  }

  // 4. Focus visibility (sample of focusable elements)
  const focusables = [...document.querySelectorAll('a[href],button,input,select,textarea,[tabindex]:not([tabindex="-1"])')].slice(0, 25);
  let noFocus = 0;
  for (const el of focusables) {
    el.focus();
    const s = getComputedStyle(el);
    const hasOutline = s.outlineStyle !== 'none' && parseFloat(s.outlineWidth) > 0;
    const hasShadow = s.boxShadow && s.boxShadow !== 'none';
    if (!hasOutline && !hasShadow) noFocus++;
    el.blur();
  }
  if (noFocus > 0) push('high', 'focus-visible', `${noFocus}/${focusables.length} sampled interactive elements show no visible focus indicator.`);

  // 5. Accessible names on controls
  const namelessBtns = [...document.querySelectorAll('button,a[href]')].filter((el) => {
    const text = (el.textContent || '').trim();
    const label = el.getAttribute('aria-label') || el.getAttribute('title');
    const hasImg = el.querySelector('img[alt]:not([alt=""]), svg[aria-label], [aria-hidden="false"]');
    return !text && !label && !hasImg;
  });
  if (namelessBtns.length) push('high', 'accessible-name', `${namelessBtns.length} buttons/links have no accessible name.`);

  // 6. Heading structure
  const h1 = document.querySelectorAll('h1');
  if (h1.length === 0) push('medium', 'headings', 'No <h1> on the page.');
  else if (h1.length > 1) push('low', 'headings', `${h1.length} <h1> elements (expected 1).`);

  // 7. Document metadata
  if (!document.querySelector('meta[name=viewport]')) push('high', 'viewport-meta', 'Missing <meta name="viewport">: mobile rendering will break.');
  if (!document.documentElement.getAttribute('lang')) push('medium', 'html-lang', 'Missing lang attribute on <html>.');

  // 8. Approximate text contrast (sampled)
  const toRgb = (c) => { const m = c.match(/rgba?\(([^)]+)\)/); if (!m) return null; const p = m[1].split(',').map((x) => parseFloat(x)); return { r: p[0], g: p[1], b: p[2], a: p[3] ?? 1 }; };
  const lum = ({ r, g, b }) => { const f = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; }; return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b); };
  const ratio = (a, b) => { const L1 = lum(a), L2 = lum(b); return (Math.max(L1, L2) + 0.05) / (Math.min(L1, L2) + 0.05); };
  const bgOf = (el) => { let n = el; while (n) { const c = toRgb(getComputedStyle(n).backgroundColor); if (c && c.a !== 0) return c; n = n.parentElement; } return { r: 255, g: 255, b: 255, a: 1 }; };
  const textEls = [...document.querySelectorAll('p,span,a,li,h1,h2,h3,h4,button,label,td')]
    .filter((el) => (el.textContent || '').trim().length > 1 && el.offsetParent !== null).slice(0, 120);
  let lowContrast = 0;
  for (const el of textEls) {
    const s = getComputedStyle(el);
    const fg = toRgb(s.color); if (!fg) continue;
    const bg = bgOf(el);
    const size = parseFloat(s.fontSize);
    const bold = parseInt(s.fontWeight, 10) >= 700;
    const large = size >= 24 || (size >= 18.66 && bold);
    const need = large ? 3 : 4.5;
    if (ratio(fg, bg) < need - 0.05) lowContrast++;
  }
  if (lowContrast > 0) push('medium', 'contrast', `~${lowContrast}/${textEls.length} sampled text nodes below WCAG AA contrast (approximate).`);

  // 9. Credential field reveal toggle
  const pwFields = [...document.querySelectorAll('input[type=password]')].filter((el) => el.offsetParent !== null);
  const noToggle = pwFields.filter((el) => {
    const scope = el.closest('form,fieldset,div') || el.parentElement;
    return !scope || !scope.querySelector('button,[role=button],label[for],[type=checkbox],[aria-pressed]');
  });
  if (noToggle.length) push('medium', 'password-toggle', `${noToggle.length} visible password field(s) have no adjacent show/hide toggle.`);

  return findings;
}

// Scroll through the full page to trigger intersection observers and lazy
// loading, then return to the top. Without this, full-page screenshots of
// scroll-reveal sites capture blank sections because the content is still at
// zero opacity, a common false "blank section" reading.
async function autoScroll(page) {
  await page.evaluate(async () => {
    await new Promise((res) => {
      let y = 0;
      const step = Math.max(200, Math.floor(window.innerHeight * 0.8));
      const timer = setInterval(() => {
        window.scrollBy(0, step);
        y += step;
        if (y >= document.body.scrollHeight) { clearInterval(timer); res(); }
      }, 80);
    });
    window.scrollTo(0, 0);
  });
  await page.waitForTimeout(300);
}

async function launchBrowser(executable) {
  const exe = executable || process.env.PW_EXECUTABLE_PATH;
  try {
    return await chromium.launch(exe ? { executablePath: exe } : {});
  } catch {
    // Fall back to a common preinstalled path on managed images.
    return await chromium.launch({ executablePath: '/opt/pw-browsers/chromium' });
  }
}

async function main() {
  const args = parseArgs(process.argv);
  const target = args.url || pathToFileURL(resolve(args.file)).href;
  const outDir = resolve(args.out);
  await mkdir(`${outDir}/screenshots`, { recursive: true });

  const browser = await launchBrowser(args.executable);
  const consoleErrors = [];
  const results = [];

  for (const vp of VIEWPORTS) {
    const ctx = await browser.newContext({ viewport: { width: vp.width, height: vp.height }, deviceScaleFactor: 1 });
    const page = await ctx.newPage();
    page.on('console', (m) => { if (m.type() === 'error') consoleErrors.push(`[${vp.name}] ${m.text()}`); });
    page.on('pageerror', (e) => consoleErrors.push(`[${vp.name}] pageerror: ${e.message}`));
    await page.goto(target, { waitUntil: 'networkidle', timeout: 30000 }).catch(() => page.goto(target, { waitUntil: 'load', timeout: 30000 }));
    await page.waitForTimeout(400);
    await autoScroll(page);
    const shot = `screenshots/${vp.name}.png`;
    await page.screenshot({ path: `${outDir}/${shot}`, fullPage: true });
    const findings = await page.evaluate(inPageChecks);
    results.push({ vp, shot, findings });
    await ctx.close();
  }
  await browser.close();

  // Aggregate findings, deduplicating by check and message while tracking the
  // viewports in which each occurred.
  const agg = new Map();
  for (const { vp, findings } of results) {
    for (const f of findings) {
      const key = f.check + '|' + f.message;
      if (!agg.has(key)) agg.set(key, { ...f, viewports: [] });
      agg.get(key).viewports.push(vp.name);
    }
  }
  const order = { high: 0, medium: 1, low: 2 };
  const all = [...agg.values()].sort((a, b) => order[a.severity] - order[b.severity]);

  // Markdown report
  const lines = [];
  lines.push(`# Design Audit — ${target}`, '');
  lines.push(`Viewports: ${VIEWPORTS.map((v) => v.width).join(' / ')} px  ·  Heuristic pass only; pair with the SKILL.md procedure for interaction flows and visual quality.`, '');
  const counts = { high: 0, medium: 0, low: 0 };
  all.forEach((f) => counts[f.severity]++);
  lines.push(`**Findings:** ${counts.high} high · ${counts.medium} medium · ${counts.low} low`, '');
  if (consoleErrors.length) {
    lines.push(`**Console errors (${consoleErrors.length}):**`);
    consoleErrors.slice(0, 10).forEach((e) => lines.push(`- \`${e}\``));
    lines.push('');
  }
  for (const sev of ['high', 'medium', 'low']) {
    const group = all.filter((f) => f.severity === sev);
    if (!group.length) continue;
    lines.push(`## ${sev.toUpperCase()}`);
    for (const f of group) {
      lines.push(`- **${f.check}** — ${f.message}${f.detail ? ` _(${f.detail})_` : ''}  \n  Seen at: ${f.viewports.join(', ')}`);
    }
    lines.push('');
  }
  lines.push('## Screenshots', '');
  results.forEach(({ vp, shot }) => lines.push(`- ${vp.name} (${vp.width}×${vp.height}): \`${shot}\``));
  lines.push('');

  await writeFile(`${outDir}/report.md`, lines.join('\n'), 'utf8');
  await writeFile(`${outDir}/report.json`, JSON.stringify({ target, consoleErrors, findings: all }, null, 2), 'utf8');

  console.log(`\nAudit complete -> ${outDir}/report.md`);
  console.log(`  ${counts.high} high · ${counts.medium} medium · ${counts.low} low  ·  ${consoleErrors.length} console errors`);
  process.exit(counts.high > 0 ? 2 : 0);
}

main().catch((e) => { console.error(e); process.exit(1); });