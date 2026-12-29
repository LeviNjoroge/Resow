// Runs before every build. Turns the shared sources into what the site needs, so nothing is copied by hand:
//   ../design-system tokens.json -> src/generated/tokens.css
//   ../design-system Inter       -> src/generated/inter.woff2 (only the letters and weights used here)
//   ../brand                     -> public/favicon.svg, public/apple-touch-icon.png
//   films/                       -> public/films, with each file's fingerprint in its name
import { createHash } from 'node:crypto';
import { copyFile, mkdir, readFile, rm, writeFile } from 'node:fs/promises';
import path from 'node:path';
import subsetFont from 'subset-font';

const root = path.resolve(import.meta.dirname, '..');
const design = path.join(root, '../design-system/project');
const out = path.join(root, 'src/generated');
await mkdir(out, { recursive: true });

const tokens = JSON.parse(await readFile(path.join(design, 'tokens.json'), 'utf8'));
const used = ['ground', 'surface', 'ink', 'line', 'control', 'sprout', 'surface-tint', 'ink-soft', 'accent', 'on-accent'];
const colour = Object.fromEntries(used.map((n) => {
  const t = tokens.color.tokens.find((x) => x.name === n);
  if (!t) throw new Error(`tokens.json has no colour called ${n}`);
  return [n, t.value];
}));

const rgb = (hex) => [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16));
const hex = (c) => '#' + c.map((v) => Math.round(v).toString(16).padStart(2, '0')).join('');
const mix = (a, b, t) => hex(rgb(a).map((v, i) => v + (rgb(b)[i] - v) * t));
// A gradient that starts and ends gently (ease in, ease out) instead of changing at one steady rate.
const eased = (a, b, steps = 10) =>
  Array.from({ length: steps + 1 }, (_, i) => {
    const x = i / steps;
    return `${mix(a, b, x * x * (3 - 2 * x))} ${Math.round(x * 100)}%`;
  }).join(',');

const vars = (m) => [
  ...used.map((n) => `--${n}:${colour[n][m]}`),
  `--tint-to-ground:linear-gradient(${eased(colour['surface-tint'][m], colour.ground[m])})`,
  `--ground-to-tint:linear-gradient(${eased(colour.ground[m], colour['surface-tint'][m])})`,
  // Behind highlighted words.
  `--mark:${mix(colour['surface-tint'][m], colour.sprout[m], 0.3)}`,
  // Shadows are the accent green, darkened, never grey.
  `--shadow:${m === 'light' ? '41 76 42' : '2 10 3'}`,
].join(';');
const fixed = [...tokens.spacing.tokens, ...tokens.radius.tokens].map((t) => `--${t.name}:${t.value}`).join(';');
const brand = {
  light: (await readFile(path.join(root, '../brand/resow-logo.svg'), 'utf8')).match(/fill="(#\w{6})"/)[1],
  dark: (await readFile(path.join(root, '../brand/resow-logo-on-dark.svg'), 'utf8')).match(/fill="(#\w{6})"/)[1],
};
await writeFile(path.join(out, 'tokens.css'),
  `/* Made by scripts/prepare.mjs from design-system/project/tokens.json. Do not edit. */\n` +
  `:root{color-scheme:light;${vars('light')};--logo:${brand.light};${fixed}}\n` +
  // Light for everybody. public/site.js sets this for a visitor who chose dark.
  `:root[data-look=dark]{color-scheme:dark;${vars('dark')};--logo:${brand.dark}}\n`);

const letters = Array.from({ length: 95 }, (_, i) => String.fromCharCode(32 + i)).join('') + ' ©é–—‘’“”…☐';
const inter = await subsetFont(await readFile(path.join(design, 'fonts/Inter-latin.woff2')), letters, {
  targetFormat: 'woff2',
  variationAxes: { wght: { min: 400, max: 700 }, opsz: { min: 14, max: 32 } },
});
await writeFile(path.join(out, 'inter.woff2'), inter);

await mkdir(path.join(root, 'public'), { recursive: true });
await copyFile(path.join(root, '../brand/favicon.svg'), path.join(root, 'public/favicon.svg'));
await copyFile(path.join(root, '../brand/apple-touch-icon-180.png'), path.join(root, 'public/apple-touch-icon.png'));

const films = {};
await rm(path.join(root, 'public/films'), { recursive: true, force: true });
await mkdir(path.join(root, 'public/films'), { recursive: true });
for (const file of ['tutorial.mp4', 'captions.vtt']) {
  const [name, kind] = file.split('.');
  const mark = createHash('sha256').update(await readFile(path.join(root, 'films', file))).digest('hex').slice(0, 10);
  films[name] = `/films/${name}.${mark}.${kind}`;
  await copyFile(path.join(root, 'films', file), path.join(root, 'public', films[name]));
}
await writeFile(path.join(out, 'films.json'), JSON.stringify(films));
console.log(`prepared: tokens, Inter ${(inter.length / 1024).toFixed(1)} KB, brand files`);
