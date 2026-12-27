// Makes the pictures that are committed to the repository:
//   screens/<name>.png and <name>-dark.png   from the app's design drawings (--screens <folder>)
//   public/preview.png, public/previews/*    the 1200x630 link previews
// Needs Playwright, which is not a dependency of the site: npm install --no-save playwright
import { createRequire } from 'node:module';
import { mkdir, readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import path from 'node:path';
import sharp from 'sharp';
import { pages } from '../src/lib/pages.mjs';

const require = createRequire(import.meta.url);
const { chromium } = require('playwright');
const root = path.resolve(import.meta.dirname, '..');
const design = path.join(root, '../design-system/project');
const font = (await readFile(path.join(design, 'fonts/Inter-latin.woff2'))).toString('base64');
const fontFace = `@font-face{font-family:Inter;font-weight:100 900;src:url(data:font/woff2;base64,${font})}`;
const browser = await chromium.launch();

const drawings = {
  accept: 'Accept', share: 'ShareReady', covering: 'CoveringPerson', 'hand-back': 'HandBack',
  'log-visit': 'LogVisit', today: 'Main', person: 'Person', study: 'StudyPerson',
  schedule: 'Schedule', 'install-iphone': 'InstallIphone', backup: 'Backup', 'welcome-web': 'WelcomeWeb',
};

const from = process.argv.indexOf('--screens');
if (from > -1) {
  const source = path.resolve(process.argv[from + 1]);
  const css = await readFile(path.join(source, 'resow.css'), 'utf8');
  for (const [name, file] of Object.entries(drawings)) {
    const html = await readFile(path.join(source, `${file}.dc.html`), 'utf8');
    const phone = html.match(/<div class="rs-phone[\s\S]*?(?=<\/x-dc>)/)[0];
    for (const dark of [false, true]) {
      const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 3 });
      await page.setContent(`<!doctype html><html lang="en"><head><style>${fontFace}${css}</style></head><body>${phone}</body></html>`);
      if (dark) await page.evaluate(() => document.querySelector('.rs-phone').classList.add('dark'));
      await page.evaluate(() => document.fonts.ready);
      const shot = await page.screenshot();
      await sharp(shot).png({ palette: true, colours: 128, effort: 10 }).toFile(path.join(root, 'screens', `${name}${dark ? '-dark' : ''}.png`));
      await page.close();
    }
    console.log('screen', name);
  }
}

if (!process.argv.includes('--no-previews')) {
  const logo = await readFile(path.join(root, '../brand/resow-logo.svg'), 'utf8');
  await mkdir(path.join(root, 'public/previews'), { recursive: true });
  const page = await browser.newPage({ viewport: { width: 1200, height: 630 } });
  for (const p of pages) {
    if (!p.preview) continue;
    await page.setContent(`<!doctype html><html lang="en"><head><style>${fontFace}
      *{margin:0;box-sizing:border-box}body{width:1200px;height:630px;background:#FEFAEB;color:#294C2A;font-family:Inter;padding:72px 80px;display:flex;flex-direction:column;justify-content:space-between;font-optical-sizing:auto}
      svg{height:84px;width:auto;align-self:flex-start}h1{font-size:76px;line-height:1.08;letter-spacing:-.028em;font-weight:700;max-width:1000px;text-wrap:balance}
      p{font-size:27px;font-weight:500}</style></head><body>${logo}<h1>${p.previewText ?? p.h1}</h1><p>${p.previewNote ?? 'An unofficial app, coming to Android and iPhone web.'}</p></body></html>`);
    await page.evaluate(() => document.fonts.ready);
    const out = path.join(root, 'public', p.preview);
    await sharp(await page.screenshot()).png({ palette: true, effort: 10 }).toFile(out);
    if (!existsSync(out)) throw new Error(out);
    console.log('preview', p.preview);
  }
}
await browser.close();
