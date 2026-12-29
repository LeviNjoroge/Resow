// Checks the built site. `npm run check` builds and checks it three times: as it is, with the release links and
// the feedback form switched on (RESOW_CHECK=open), and with the Android file (RESOW_CHECK=apk).
// `npm run check:launch` also fails while any blank is left in the legal pages.
import { createHash } from 'node:crypto';
import { existsSync } from 'node:fs';
import { readdir, readFile } from 'node:fs/promises';
import path from 'node:path';
import { brotliCompressSync } from 'node:zlib';
import { parse } from 'node-html-parser';
import sharp from 'sharp';
import { pages } from '../src/lib/pages.mjs';
import { redirects } from '../src/lib/redirects.mjs';
import { androidLink, apkPath, feedback, release, site, waitlist, waitlistOpen } from '../src/site.config.mjs';
import { start } from './serve.mjs';

const root = path.resolve(import.meta.dirname, '..');
const dist = path.resolve(root, process.env.RESOW_DIST ?? 'dist');
const open = process.env.RESOW_CHECK === 'open';
const launch = process.argv.includes('--launch');
const problems = [];
let count = 0;
const ok = (good, where, what) => { count++; if (!good) problems.push(`${where}: ${what}`); };
const squash = (s) => s.replace(/\s+/g, ' ').trim();

const files = (await readdir(dist, { recursive: true })).filter((f) => f.endsWith('.html'));
const addressOf = (f) => (f === 'index.html' ? '/' : '/' + f.replace('.html', ''));
const docs = new Map();
for (const f of files) {
  const raw = await readFile(path.join(dist, f), 'utf8');
  docs.set(addressOf(f), { raw, doc: parse(raw, { comment: true }) });
}
// The whole site. A new page is a decision, so it has to be added here on purpose.
const agreed = ['/', '/install', '/feedback', '/privacy', '/terms', '/notices', '/your-details'];
ok(pages.map((p) => p.path).join() === agreed.join(), 'site', `pages are ${pages.map((p) => p.path)}`);
const hidden = ['/404', '/s', '/feedback/thanks', '/feedback/check', '/feedback/not-sent', '/waitlist/joined', '/waitlist/check', '/waitlist/not-sent'];
// The one script. Its address must carry the fingerprint of the file, or browsers would keep an old one for a year.
const js = await readFile(path.join(dist, 'site.js'), 'utf8');
const script = `<script src="/site.js?v=${createHash('sha256').update(js).digest('hex').slice(0, 10)}"></script>`;
const forms = { '/feedback': Boolean(feedback.endpoint), '/install': waitlistOpen };
ok(docs.size === pages.length + hidden.length, 'site', `${docs.size} pages built, ${pages.length + hidden.length} expected`);

const seen = { title: new Map(), description: new Map() };
for (const [url, { raw, doc }] of docs) {
  const p = pages.find((x) => x.path === url);
  const metas = (k, v) => doc.querySelectorAll(`meta[${k}="${v}"]`).map((m) => m.getAttribute('content'));
  const one = (k, v) => { const m = metas(k, v); ok(m.length === 1 && m[0], url, `needs exactly one ${v}`); return m[0] ?? ''; };

  // On every page, hidden or not.
  const titles = doc.querySelectorAll('head > title');
  const title = titles[0]?.text ?? '';
  const description = one('name', 'description');
  ok(titles.length === 1 && title, url, 'needs exactly one title');
  ok(doc.querySelectorAll('h1').length === 1, url, 'needs exactly one h1');
  ok(doc.querySelector('html').getAttribute('lang') === 'en', url, 'language missing');
  const scripts = (raw.match(/<script\b[\s\S]*?<\/script>/gi) ?? []).filter((x) => !x.startsWith('<script type="application/ld+json">'));
  ok(scripts.join() === (url === '/s' ? '' : script), url, `scripts: ${scripts.join() || 'none'}`);
  ok(raw.split(/<script\b/i).length - 1 === (raw.match(/<script\b[\s\S]*?<\/script>/gi) ?? []).length, url, 'a script that is never closed');
  ok(!/ on\w+\s*=/i.test(raw.replace(/<style[\s\S]*?<\/style>/g, '').replace(/>[^<]*</g, '><')) && !/javascript:/i.test(raw), url, 'contains a script in an attribute');
  ok(doc.querySelectorAll('button.look').length === (url === '/s' ? 0 : 1), url, 'the dark mode switch belongs on every page but /s');
  if (url !== '/s') { const b = doc.querySelector('button.look'); ok(b.getAttribute('role') === 'switch' && b.getAttribute('aria-label') === 'Dark mode', url, 'the dark mode switch has no name'); }
  ok(doc.querySelectorAll('meta[name="theme-color"]').length === 1 && !/prefers-color-scheme/.test(raw), url, 'the look must follow the visitor, not the device');
  ok(!/<(iframe|object|embed)\b/i.test(raw), url, 'contains an iframe or embed');
  ok(doc.querySelectorAll('form').length === (forms[url] ? 1 : 0) && Boolean(doc.querySelector('input,textarea,select,button:not(.look,.play)')) === Boolean(forms[url]), url, 'a form is only for /feedback and /install, and only once it has an address');
  ok(!/ style="/.test(raw), url, 'inline style attribute, which the security policy blocks');
  ok(/It is not affiliated with or endorsed by the Watch Tower Bible and Tract Society of Pennsylvania/.test(squash(doc.text)), url, 'unofficial notice missing');
  ok(!/\bJW\b/.test(title + (doc.querySelector('h1')?.text ?? '') + url), url, '"JW" in a title, heading or address');
  for (const w of doc.text.match(/Jehovah.{0,12}/g) ?? []) ok(/^Jehovah['’]s Witness/.test(w), url, `spelling: "${w}"`);
  ok(!/!/.test(doc.querySelector('main').text), url, 'exclamation mark');

  const levels = doc.querySelectorAll('h1,h2,h3,h4').map((h) => +h.tagName[1]);
  ok(levels.every((l, i) => i === 0 || l <= levels[i - 1] + 1), url, 'a heading level is skipped');
  const ids = doc.querySelectorAll('[id]').map((e) => e.id);
  ok(new Set(ids).size === ids.length, url, 'the same id twice');

  for (const img of doc.querySelectorAll('img')) {
    ok((img.getAttribute('alt') ?? '').length > 20, url, 'an image needs useful alt text');
    ok(img.getAttribute('width') && img.getAttribute('height'), url, 'an image needs width and height');
  }

  // Nothing is fetched from anywhere else, and everything fetched exists.
  const fetched = [
    ...doc.querySelectorAll('img[src],source[src],track[src],video[src]').map((e) => e.getAttribute('src')),
    ...doc.querySelectorAll('img[srcset],source[srcset]').flatMap((e) => e.getAttribute('srcset').split(',').map((s) => s.trim().split(' ')[0])),
    ...doc.querySelectorAll('script[src]').map((e) => e.getAttribute('src').split('?')[0]),
    ...doc.querySelectorAll('link').filter((l) => l.getAttribute('rel') !== 'canonical').map((e) => e.getAttribute('href')),
    ...[...raw.matchAll(/url\((['"]?)([^'")]+)\1\)/g)].map((m) => m[2]),
  ];
  for (const f of fetched) ok(/^\/(?!\/)/.test(f) && existsSync(path.join(dist, f)), url, `fetches ${f}`);

  for (const a of doc.querySelectorAll('a')) {
    const href = a.getAttribute('href') ?? '';
    ok(squash(a.text) || a.getAttribute('aria-label'), url, `link with no words: ${href}`);
    if (/^https:\/\//.test(href)) continue;
    if (/^mailto:/.test(href)) { ok(href === 'mailto:support@lensor.tech', url, `wrong address ${href}`); continue; }
    const [to, anchor] = href.split('#');
    const target = to === '' ? url : to;
    if (target === apkPath) { ok(existsSync(path.join(dist, target)), url, 'the Android app is missing'); continue; }
    ok(docs.has(target) && !hidden.includes(target) || target === url, url, `broken link ${href}`);
    if (anchor && docs.has(target)) ok(docs.get(target).doc.querySelector(`[id="${anchor}"]`), url, `broken anchor ${href}`);
  }

  if (hidden.includes(url)) {
    ok(one('name', 'robots') === 'noindex, nofollow', url, 'must be noindex, nofollow');
    ok(!doc.querySelector('link[rel=canonical]'), url, 'a hidden page has no canonical');
    continue;
  }

  // On the pages people search for.
  ok(p, url, 'is not in src/lib/pages.mjs');
  if (!p) continue;
  ok(title.length <= 60, url, `title is ${title.length} characters`);
  ok(description.length >= 70 && description.length <= 165, url, `description is ${description.length} characters`);
  for (const [k, v] of [['title', title], ['description', description]]) {
    ok(!seen[k].has(v), url, `same ${k} as ${seen[k].get(v)}`);
    seen[k].set(v, url);
  }
  ok(!metas('name', 'robots').length, url, 'must not carry a robots tag');
  const canonical = doc.querySelectorAll('link[rel=canonical]').map((l) => l.getAttribute('href'));
  ok(canonical.length === 1 && canonical[0] === site.url + url, url, `canonical is ${canonical}`);
  ok(one('property', 'og:url') === site.url + url, url, 'og:url differs from the canonical');
  ok(one('property', 'og:title') === title && one('name', 'twitter:title') === title, url, 'share title differs');
  ok(one('property', 'og:description') === description && one('name', 'twitter:description') === description, url, 'share description differs');
  one('property', 'og:type');
  ok(one('name', 'twitter:card') === 'summary_large_image', url, 'twitter card');
  const image = one('property', 'og:image');
  ok(image === one('name', 'twitter:image') && image.startsWith(site.url + '/'), url, 'preview image address');
  const file = path.join(dist, image.replace(site.url, ''));
  ok(existsSync(file), url, 'preview image missing');
  if (existsSync(file)) {
    const m = await sharp(file).metadata();
    ok(m.width === 1200 && m.height === 630, url, `preview image is ${m.width}x${m.height}`);
  }
  ok(!/last updated/i.test(doc.text), url, 'shows a last-updated date, which the owner took out');
  ok(p.kind === 'legal' || /Resow/.test(description + doc.querySelector('main').text), url, 'never mentions Resow');

  const blocks = doc.querySelectorAll('script[type="application/ld+json"]');
  ok(blocks.length === 1, url, 'needs one block of structured data');
  try {
    const data = JSON.parse(blocks[0].text);
    ok(data['@context'] === 'https://schema.org', url, 'structured data context');
    const types = data['@graph'].map((n) => n['@type']);
    const want = { home: ['WebSite', 'MobileApplication'], page: ['BreadcrumbList'], legal: ['BreadcrumbList'] }[p.kind];
    ok(want.every((t) => types.includes(t)), url, `structured data has ${types}`);
    ok(!/aggregateRating|"Review"|FAQPage/.test(blocks[0].text), url, 'claims a rating, a review or a FAQ');
    if (url === '/install') ok(types.includes('WebApplication'), url, 'structured data for the web app missing');
    const apps = data['@graph'].filter((n) => /Application$/.test(n['@type']));
    ok(apps.length === (p.kind === 'home' || url === '/install' ? 1 : 0), url, `${apps.length} apps in the structured data`);
    ok(apps.every((n) => Boolean(n.creativeWorkStatus) === !(n['@type'] === 'WebApplication' ? release.webApp : androidLink)), url, 'structured data must say whether the app is out');
  } catch (e) { ok(false, url, `structured data does not parse: ${e.message}`); }

  if (p.kind === 'legal') {
    // The words of the source, with only the Markdown signs removed, must equal the words on the page.
    const source = await readFile(path.join(root, '../legal', p.file), 'utf8');
    ok(createHash('sha256').update(source).digest('hex').startsWith(p.hash), url, `legal/${p.file} changed: update its date and hash in src/lib/pages.mjs`);
    const words = source
      .replace(/^\|[\s|:-]+\|$/gm, '').replace(/\[([^\]]+)\]\([^)]+\)/g, '$1').replace(/^#+ /gm, '')
      .replace(/^- /gm, '').replace(/[|*]/g, ' ');
    const plain = (s) => s.replace(/\s+/g, '');
    const shown = doc.querySelector('[data-legal]').text;
    ok(plain(words) === plain(shown), url, `words differ from legal/${p.file}`);
    const blanks = [...new Set(source.match(/\[[A-Z][A-Z' ]+\]/g) ?? [])];
    for (const b of blanks) ok(shown.includes(b), url, `blank ${b} is hidden`);
    if (blanks.length) {
      console.log(`${launch ? 'BLANK' : 'note '} ${url} still has ${blanks.join(', ')}`);
      if (launch) ok(false, url, `blanks: ${blanks.join(', ')}`);
    }
  }
}

// What depends on the switches in src/site.config.mjs.
const text = (u) => squash(docs.get(u).doc.text);
const hrefs = (u, where) => docs.get(u).doc.querySelectorAll(`${where} a`).map((a) => a.getAttribute('href'));
const allOut = Boolean(androidLink && release.webApp);
for (const [url, { doc }] of docs) {
  ok(hrefs(url, 'header').includes('/install'), url, 'header needs the install button');
  ok(hrefs(url, 'footer').includes('/feedback') && hrefs(url, 'footer').includes('/install'), url, 'footer needs feedback and install');
  ok(hrefs(url, 'footer').includes('https://linkedin.com/in/LeviNjorogeJr') && /Developed by Levi Njoroge Jr\./.test(squash(doc.querySelector('footer').text)), url, 'footer needs the developer');
  for (const b of doc.querySelectorAll('a.button')) ok(b.getAttribute('href') !== '#', url, 'a button that goes nowhere');
}
// Installing is the point of the site: on the first screen and at the end of the home page, and complete on /install.
for (const where of ['.hero', '#install']) {
  const buttons = docs.get('/').doc.querySelectorAll(`${where} .button`);
  ok(buttons.length === 1 && buttons[0].getAttribute('href') === '/install' && squash(buttons[0].text) === (androidLink || release.webApp ? 'Install' : 'How to install it'), `/ ${where}`, 'needs one install button, for everybody');
  ok(/Android, iPhone and computers/.test(squash(docs.get('/').doc.querySelector(where).text)), `/ ${where}`, 'must name every kind of device');
}
const install = docs.get('/install').doc;
ok(hrefs('/install', '#android').includes(androidLink) === Boolean(androidLink), '/install', 'the Android button differs from the switch');
ok(install.querySelectorAll('#android .button').every((b) => b.tagName === 'BUTTON' || [androidLink, release.webApp].includes(b.getAttribute('href'))), '/install', 'a button for something that is not out');
ok(install.querySelectorAll('#android .option').length === (release.android ? 2 : 3), '/install', 'Android needs the file, Google Play and the web app');
ok(install.querySelectorAll('.devices a').map((a) => a.getAttribute('href')).join() === '#android,#iphone,#computer' && install.querySelectorAll('.panel').map((x) => x.id).join() === 'android,iphone,computer', '/install', 'one link and one section for each kind of device, Android first');
for (const u of ['/', '/install']) {
  if (u === '/install') ok(hrefs(u, 'main').includes(release.webApp) === Boolean(release.webApp), u, 'the web app link differs from the switch');
  ok(/isn’t out yet/.test(text(u)) === !allOut, u, 'must say plainly what is not out yet');
  ok(/protects? (them|your notes) less/.test(text(u)) && /browser’s data can (also )?remove/.test(text(u)), u, 'must say that the web app protects notes less');
}
for (const id of ['iphone', 'computer', ...(release.apk && !release.android ? ['android'] : [])]) ok(install.querySelector(`#${id} ol li`), '/install', `no steps for ${id}`);
ok(/Add to Home Screen/.test(text('/install')) && /Share/.test(text('/install')), '/install', 'iPhone steps missing');
// The home page introduces the app. It is not a manual.
const homeWords = squash(docs.get('/').doc.querySelector('main').text).split(' ').length;
ok(homeWords <= 280, '/', `${homeWords} words, 280 at most`);
const shots = docs.get('/').doc.querySelectorAll('.screen').length;
ok(shots === 4, '/', `${shots} pictures of the app, 4 expected`);
ok(docs.get('/').doc.querySelectorAll('.screen .by-day img').length === 4 && docs.get('/').doc.querySelectorAll('.screen .by-night img[loading=lazy]').length === 4, '/', 'every picture needs a light one, and a dark one that only dark mode downloads');
const kinds = Object.values(JSON.parse(await readFile(path.join(root, 'screens/screens.json'), 'utf8'))).map((k) => k.kind);
ok((kinds.every((k) => k === 'screenshot') ? /Screenshots of Resow/ : /Design drawings/).test(squash(docs.get('/').doc.querySelector('.note').text)), '/', 'must say what the pictures are');
ok(![...docs.values()].some(({ raw }) => /play\.google\.com\/store/.test(raw)) || release.android, 'site', 'links to a store before release');
const formPage = docs.get('/feedback').doc;
ok(/Feedback opens when Resow is released/.test(text('/feedback')) === !feedback.endpoint, '/feedback', 'must say when feedback opens');
ok(formPage.querySelector('meta[name=referrer]').getAttribute('content') === (feedback.endpoint ? 'strict-origin' : 'no-referrer'), '/feedback', 'referrer policy');
if (feedback.endpoint) {
  const form = formPage.querySelector('form');
  ok(form.getAttribute('method') === 'post' && form.getAttribute('action') === feedback.endpoint && /^https:/.test(feedback.endpoint), '/feedback', 'form address');
  const named = form.querySelectorAll('input,textarea,select');
  ok([...new Set(named.map((e) => e.getAttribute('name')))].join() === 'kind,message,email,website', '/feedback', 'form fields');
  for (const e of named) ok(e.parentNode.tagName === 'LABEL' || form.querySelector(`label[for="${e.id}"]`), '/feedback', `no label for ${e.getAttribute('name')}`);
  const m = form.querySelector('textarea');
  ok(m.hasAttribute('required') && m.getAttribute('maxlength') === '2000', '/feedback', 'message is required, up to 2000');
  ok(!form.querySelector('[name=email]').hasAttribute('required'), '/feedback', 'the email is optional');
  ok(/include names, addresses or notes about people you visit/.test(squash(form.text)), '/feedback', 'privacy line missing');
  const policyText = await readFile(path.join(root, '../legal/privacy-policy.md'), 'utf8');
  ok(open || /feedback/i.test(policyText), '/feedback', 'the form is on, but the privacy policy does not mention feedback');
}

ok(install.querySelector('meta[name=referrer]').getAttribute('content') === (waitlistOpen ? 'strict-origin' : 'no-referrer'), '/install', 'referrer policy');
if (waitlistOpen) {
  const form = install.querySelector('form');
  ok(form.getAttribute('method') === 'post' && form.getAttribute('action') === waitlist.endpoint && /^https:/.test(waitlist.endpoint), '/install', 'waitlist address');
  const named = form.querySelectorAll('input,textarea,select');
  ok(named.map((e) => e.getAttribute('name')).join() === 'email,website', '/install', 'waitlist fields');
  for (const e of named) ok(form.querySelector(`label[for="${e.id}"]`), '/install', `no label for ${e.getAttribute('name')}`);
  ok(form.querySelector('[name=email]').hasAttribute('required') && form.querySelector('[name=email]').getAttribute('type') === 'email', '/install', 'the waitlist needs an email');
  const why = install.querySelector(`#${form.querySelector('[name=email]').getAttribute('aria-describedby')}`);
  ok(/only to tell you when Resow is on Google Play or needs testers, then delete it/.test(squash(why.text)) && why.querySelector('a[href="/privacy"]'), '/install', 'must say what the email is for');
  const policyText = await readFile(path.join(root, '../legal/privacy-policy.md'), 'utf8');
  ok(/waitlist/i.test(policyText), '/install', 'the waitlist is on, but the privacy policy does not mention it');
}
// The script shares an address with the web app's records. It may store one word under one key, and talk to nobody.
ok([...js.matchAll(/localStorage\.?(\w*)\(?([^,)]*)/g)].every(([, m, k]) => ['getItem', 'setItem', 'removeItem'].includes(m) && k === 'KEY') && /const KEY = 'resow-site-look';/.test(js), 'site.js', 'touches a stored value that is not its own');
ok(!/fetch\s*\(|XMLHttpRequest|sendBeacon|WebSocket|EventSource|indexedDB|sessionStorage|document\.cookie|\bcaches\b|serviceWorker|import\s*\(|\beval\b|innerHTML|https?:/.test(js), 'site.js', 'may not send anything, or reach any other storage');
ok(Buffer.byteLength(js) < 6000, 'site.js', `${Buffer.byteLength(js)} bytes, 6000 at most`);

if (release.apk) {
  const steps = text('/install');
  ok(/Allow from this source/.test(steps) && /Don’t uninstall Resow first/.test(steps) || release.android, '/install', 'the steps for the file are missing');
  const policyText = await readFile(path.join(root, '../legal/privacy-policy.md'), 'utf8');
  ok(!release.apk.from || /download[^.]*Android app from our website/i.test(policyText), '/install', 'the app can be downloaded here, but the privacy policy only mentions Google Play');
  ok(/^([0-9A-F]{2}:){31}[0-9A-F]{2}$/.test(release.apk.signer), 'site', 'release.apk.signer is not a fingerprint');
  ok(!release.apk.from || release.apk.from.startsWith('https://github.com/LeviNjoroge/Resow/releases/download/'), 'site', 'the Android app must come from our own releases');
}
ok(existsSync(path.join(dist, 'download')) === Boolean(release.apk), 'site', 'an Android app that the switch does not know, or none');

// The video, on the home page only, and nothing of it fetched before somebody plays it.
for (const [url, { doc }] of docs) ok(doc.querySelectorAll('video').length === (url === '/' ? 1 : 0) && doc.querySelectorAll('button.play').length === (url === '/' ? 1 : 0), url, 'the video belongs on the home page only');
const film = docs.get('/').doc.querySelector('video');
const filmAt = film.getAttribute('src');
ok(film.getAttribute('preload') === 'none' && film.hasAttribute('controls') && !film.hasAttribute('autoplay') && film.querySelector('track[kind=captions]'), '/', 'the video must wait to be played, work without the script and have captions');
ok((await readFile(path.join(dist, filmAt))).length < 12e6, '/', 'the video is too big');

// Sitemap and robots.
const sitemap = await readFile(path.join(dist, 'sitemap.xml'), 'utf8');
const listed = [...sitemap.matchAll(/<loc>([^<]+)<\/loc><lastmod>([^<]+)<\/lastmod>/g)].map((m) => `${m[1]} ${m[2]}`);
ok(listed.join() === pages.map((p) => `${site.url}${p.path} ${p.updated}`).join(), 'sitemap', 'differs from the pages');
const today = new Date(Date.now() + 14 * 36e5).toISOString().slice(0, 10);
ok(pages.every((p) => p.updated <= today), 'sitemap', 'a date is in the future');
const robots = await readFile(path.join(dist, 'robots.txt'), 'utf8');
ok(/^User-agent: \*\nAllow: \/\n\nSitemap: https:\/\/resow\.lensor\.tech\/sitemap\.xml\n$/.test(robots), 'robots.txt', 'differs from the README');

// Headers and the rewrite, as a real request sees them.
const server = await start(4399, dist);
const get = (u) => fetch('http://127.0.0.1:4399' + u, { redirect: 'manual' });
const token = await get('/s/any-token_123');
const words = await token.text();
ok(token.status === 200 && /Paste a share link/.test(words), '/s/*', 'does not serve the shared-link page');
for (const u of ['/s', '/s/any-token_123', '/s/a/b']) {
  const r = await get(u);
  ok(r.headers.get('x-robots-tag') === 'noindex, nofollow', u, 'X-Robots-Tag');
  ok(r.headers.get('referrer-policy') === 'no-referrer', u, 'Referrer-Policy');
  ok(r.headers.get('cache-control') === 'no-store, no-transform', u, 'Cache-Control');
  const csp = r.headers.get('content-security-policy');
  ok(/default-src 'none'/.test(csp) && !/script-src|unsafe/.test(csp), u, 'no script may ever run beside a shared key');
}
ok(!/Mary|Grace|Daniel|Ruth/.test(words), '/s/*', 'shows a name');
// Removed pages lead to one that exists, on every kind of host.
const vercel = JSON.parse(await readFile(path.join(root, '.vercel/output/config.json'), 'utf8'));
const nginx = await readFile(path.join(root, 'hosting/nginx.conf'), 'utf8');
for (const [from, to] of redirects) {
  const r = await get(from);
  ok(r.status === 301 && r.headers.get('location') === to, from, `should redirect to ${to}`);
  const [page, anchor] = to.split('#');
  ok(!docs.has(from) && !sitemap.includes(from) && docs.has(page), from, 'a removed page is still here, or leads nowhere');
  if (anchor) ok(docs.get(page).doc.querySelector(`[id="${anchor}"]`), from, `broken anchor ${to}`);
  ok(vercel.routes.some((v) => v.src === `^${from}$` && v.status === 301 && v.headers.Location === to), from, 'missing in .vercel/output');
  ok(nginx.includes(`location = ${from} { return 301 ${to}; }`), from, 'missing in hosting/nginx.conf');
}
const front = await get('/');
const policy = front.headers.get('content-security-policy');
const origins = [...new Set([feedback.endpoint, waitlistOpen && waitlist.endpoint].filter(Boolean).map((e) => new URL(e).origin))];
const allowed = origins.length ? `'self' ${origins.join(' ')}` : "'none'";
ok(policy.includes(`form-action ${allowed};`), '/', 'form-action');
// Our own file is the only script allowed: nothing inline, nothing from anywhere else.
const rest = policy.replace(`form-action ${allowed};`, '');
ok(/default-src 'none'/.test(rest) && /; script-src 'self';/.test(rest) && !/unsafe|http|nonce|\*/.test(rest), '/', 'security policy');
const served = await get(script.match(/src="([^"]+)"/)[1]);
ok(served.status === 200 && served.headers.get('content-type') === 'text/javascript' && /immutable/.test(served.headers.get('cache-control')), '/site.js', 'must be served as a script');
for (const u of hidden.filter((h) => /^\/(feedback|waitlist)\//.test(h))) {
  const r = await get(u);
  ok(r.status === 200 && r.headers.get('x-robots-tag') === 'noindex, nofollow', u, 'must be served, and kept out of search');
}
ok(!(await get('/feedback')).headers.get('x-robots-tag'), '/feedback', 'must be allowed in search');
if (release.apk) {
  const r = await get(apkPath);
  ok(r.status === 200 && r.headers.get('content-type') === 'application/vnd.android.package-archive', apkPath, 'must be served as an Android app');
  ok((await get('/.well-known/assetlinks.json')).headers.get('content-type') === 'application/json', 'assetlinks.json', 'must be served as JSON');
}
{
  const r = await fetch('http://127.0.0.1:4399' + filmAt, { headers: { Range: 'bytes=0-1' } });
  ok(r.status === 206 && r.headers.get('content-type') === 'video/mp4' && /immutable/.test(r.headers.get('cache-control')) && /media-src 'self'/.test(policy), filmAt, 'must be served as a video, in parts');
}
ok(!front.headers.get('x-robots-tag'), '/', 'must be allowed in search');
ok((await get('/nobody-here')).status === 404, '/nobody-here', 'should be 404');
server.close();

const leftovers = (await readdir(path.join(dist, '_astro'))).filter((f) => /\.m?js$/.test(f));
ok(!leftovers.length, 'site', `JavaScript in the build: ${leftovers}`);

console.log('\nPage                                   HTML, compressed');
for (const [url, { raw }] of docs) {
  const kb = brotliCompressSync(raw).length / 1024;
  ok(kb < 20, url, `HTML is ${kb.toFixed(1)} KB compressed`);
  console.log(`${url.padEnd(38)} ${kb.toFixed(1)} KB`);
}
if (problems.length) {
  console.error(`\n${problems.length} of ${count} checks failed:\n- ${problems.join('\n- ')}`);
  process.exit(1);
}
console.log(`\nAll ${count} checks passed on ${docs.size} pages${open ? ', with everything switched on' : process.env.RESOW_CHECK === 'apk' ? ', with the Android file' : ''}.`);
