// Runs after every build. Writes the same headers, redirects and rewrite for each kind of host, from one list:
//   dist/_headers, dist/_redirects   Cloudflare and Netlify read these as they are
//   .vercel/output                   for Vercel, which finds it there after the build
//   hosting/nginx.conf               for your own server
import { createHash } from 'node:crypto';
import { cp, mkdir, readdir, readFile, rm, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { apkPath, feedback, release, waitlist, waitlistOpen } from '../src/site.config.mjs';
import { pages } from '../src/lib/pages.mjs';
import { redirects } from '../src/lib/redirects.mjs';

const root = path.resolve(import.meta.dirname, '..');
const dist = path.resolve(root, process.env.RESOW_DIST ?? 'dist');

// The only inline style on each page is its stylesheet. Its fingerprint goes in the security policy.
const styles = new Set();
let all = '';
for (const f of (await readdir(dist, { recursive: true })).filter((x) => x.endsWith('.html'))) {
  // Cloudflare hides email addresses behind a script, and that script may not run here. This comment tells it to leave them alone.
  const html = (await readFile(path.join(dist, f), 'utf8')).replace(/<a [^>]*href="mailto:[^>]*>.*?<\/a>/gs, '<!--email_off-->$&<!--/email_off-->');
  await writeFile(path.join(dist, f), html);
  all += html;
  for (const [, css] of html.matchAll(/<style[^>]*>([\s\S]*?)<\/style>/g))
    styles.add(`'sha256-${createHash('sha256').update(css).digest('base64')}'`);
}
// Astro leaves a React runtime and full-size originals behind that no page uses.
for (const f of await readdir(path.join(dist, '_astro')))
  if (!f.endsWith('.woff2') && !all.includes(f)) await rm(path.join(dist, '_astro', f));

// The forms may be sent to our own functions, which then return people to this site. With no form, nowhere.
const origins = new Set([feedback.endpoint, waitlistOpen && waitlist.endpoint].filter(Boolean).map((e) => new URL(e).origin));
const form = origins.size ? `'self' ${[...origins].join(' ')}` : "'none'";
// connect-src lets Lighthouse read robots.txt from the page.
const policy = (...script) => ["default-src 'none'", ...script, "img-src 'self'", "media-src 'self'", "connect-src 'self'", "font-src 'self'", `style-src 'self' ${[...styles].join(' ')}`,
  "base-uri 'none'", `form-action ${form}`, "frame-ancestors 'none'", 'upgrade-insecure-requests'].join('; ');
// Our own file, /site.js, and nothing written into a page.
const csp = policy("script-src 'self'");
// A shared link holds a key. With no script-src there, no script can ever run beside it, not even ours.
const noScript = { 'Content-Security-Policy': policy() };

const everywhere = {
  'Content-Security-Policy': csp,
  'Strict-Transport-Security': 'max-age=31536000',
  'X-Content-Type-Options': 'nosniff',
  'Referrer-Policy': 'no-referrer',
  'Cross-Origin-Opener-Policy': 'same-origin',
  'Permissions-Policy': 'camera=(), geolocation=(), microphone=(), payment=(), usb=()',
};
// no-transform: Cloudflare must not add its own scripts. The policy above would stop them, but every visitor would still
// fetch their text and see errors. The price is about 20 KB, because Cloudflare then doesn't compress the page either.
const page = { 'Cache-Control': 'public, max-age=0, must-revalidate, no-transform' };
const hidden = { ...noScript, 'X-Robots-Tag': 'noindex, nofollow', 'Cache-Control': 'no-store, no-transform' };
const rules = [
  ['/*', everywhere],
  ['/_astro/*', { 'Cache-Control': 'public, max-age=31536000, immutable' }],
  ['/films/*', { 'Cache-Control': 'public, max-age=31536000, immutable' }],
  ['/previews/*', { 'Cache-Control': 'public, max-age=86400' }],
  // Its address has the file's fingerprint in it, so it never changes. It may be compressed on the way.
  ['/site.js', { 'Cache-Control': 'public, max-age=31536000, immutable' }],
  ['/preview.png', { 'Cache-Control': 'public, max-age=86400' }],
  ...pages.map((p) => [p.path, page]),
  ['/feedback/*', { 'X-Robots-Tag': 'noindex, nofollow', ...page }],
  ['/waitlist/*', { 'X-Robots-Tag': 'noindex, nofollow', ...page }],
  // The name of the file has the version in it, so a file never changes.
  ...(apkPath ? [[apkPath, { 'Content-Type': 'application/vnd.android.package-archive', 'X-Robots-Tag': 'noindex, nofollow', 'Cache-Control': 'public, max-age=31536000, immutable' }]] : []),
  ['/s', hidden],
  ['/s/*', hidden],
];

if (release.apk) {
  // The app itself. Never published unless it is exactly the file that site.config.mjs describes.
  const { from, bytes, sha256, signer } = release.apk;
  let file = Buffer.from('not an app: a stand-in for the checks');
  if (from) {
    const answer = await fetch(from);
    if (!answer.ok) throw new Error(`${from} answered ${answer.status}`);
    file = Buffer.from(await answer.arrayBuffer());
    if (file.length !== bytes) throw new Error(`the Android app is ${file.length} bytes, not ${bytes}`);
    if (createHash('sha256').update(file).digest('hex') !== sha256) throw new Error('the Android app is not the file in site.config.mjs');
    if (file.length > 25 * 1024 ** 2) throw new Error('Cloudflare refuses files over 25 MiB');
  } else if (!process.env.RESOW_CHECK) throw new Error('release.apk needs an address to fetch the file from');
  await mkdir(path.join(dist, 'download'), { recursive: true });
  await writeFile(path.join(dist, apkPath), file);
  // Lets Android open shared links in the app that was signed with this key.
  await mkdir(path.join(dist, '.well-known'), { recursive: true });
  await writeFile(path.join(dist, '.well-known/assetlinks.json'), JSON.stringify([{
    relation: ['delegate_permission/common.handle_all_urls'],
    target: { namespace: 'android_app', package_name: 'tech.lensor.resow', sha256_cert_fingerprints: [signer] },
  }], null, 2) + '\n');
}

// Cloudflare joins headers of the same name from every rule that fits, so the general one is taken off before another is set.
const block = ([p, h]) => `${p}\n${Object.entries(h).map(([k, v]) => `${p !== '/*' && k in everywhere ? `  ! ${k}\n` : ''}  ${k}: ${v}`).join('\n')}`;
// The web app at /app/ (scripts/app.sh) has its own headers, in app/web/_headers. The website's are taken off first, or
// Cloudflare would send both.
const web = (await readFile(path.join(root, '../app/web/_headers'), 'utf8')).trim().replace(/^\//gm, '/app/')
  .replace('/app/*\n', () => `/app/*\n${Object.keys(everywhere).filter((k) => !k.startsWith('Strict')).map((k) => `  ! ${k}\n`).join('')}`);
await writeFile(path.join(dist, '_headers'), `${rules.map(block).join('\n\n')}\n\n${web.replace(/\n(?=\/)/g, '\n\n')}\n`);
await writeFile(path.join(dist, '_redirects'), redirects.map(([from, to]) => `${from} ${to} 301\n`).join('') + '/s/* /s 200\n');

if (process.env.RESOW_DIST) process.exit(); // a test copy leaves the real files alone
await mkdir(path.join(root, 'hosting'), { recursive: true });

// Vercel reads vercel.json before it builds, too early for this build's fingerprint, so it gets the finished site instead.
const output = path.join(root, '.vercel/output');
await rm(output, { recursive: true, force: true });
await cp(dist, path.join(output, 'static'), { recursive: true, filter: (f) => !/[\\/]_(headers|redirects)$/.test(f) });
const files = (await readdir(dist, { recursive: true })).map((f) => f.replaceAll('\\', '/'));
const whole = (p) => `^${p.replaceAll('.', '\\.').replace('*', '.*')}$`;
await writeFile(path.join(output, 'config.json'), JSON.stringify({
  version: 3,
  routes: [
    ...rules.map(([p, headers]) => ({ src: whole(p), headers, continue: true })),
    ...redirects.map(([from, to]) => ({ src: whole(from), status: 301, headers: { Location: to } })),
    { src: '^/s/.*$', dest: '/s' },
    { src: '^/([^/].*)\\.html$', status: 308, headers: { Location: '/$1' } },
    { src: '^/([^/].*)/$', status: 308, headers: { Location: '/$1' } },
    { handle: 'filesystem' },
    { handle: 'error' },
    { src: '^/.*$', status: 404, dest: '/404' },
  ],
  // /privacy, not /privacy.html
  overrides: Object.fromEntries(files.filter((f) => f.endsWith('.html') && f !== 'index.html').map((f) => [f, { path: f.slice(0, -5) }])),
}, null, 2) + '\n');

// nginx drops inherited add_header lines when a block adds its own, so each block repeats them all.
const add = (h) => Object.entries({ ...everywhere, ...h }).map(([k, v]) => `    add_header ${k} "${v}" always;`).join('\n');
await writeFile(path.join(root, 'hosting/nginx.conf'), `# Made by scripts/hosting.mjs. Add your certificate lines.
server {
  listen 443 ssl;
  http2 on;
  server_name resow.lensor.tech;
  root /var/www/resow/dist;
  error_page 404 /404.html;
  gzip on;
  gzip_types text/css text/javascript application/javascript image/svg+xml application/xml text/plain;

  location /_astro/ {
${add({ 'Cache-Control': 'public, max-age=31536000, immutable' })}
  }
  location /films/ {
    types { video/mp4 mp4; text/vtt vtt; }
${add({ 'Cache-Control': 'public, max-age=31536000, immutable' })}
  }
  location = /site.js {
${add({ 'Cache-Control': 'public, max-age=31536000, immutable' })}
  }
  location ~ ^/s(/|$) {
    access_log off; # shared links are never written to a log
    rewrite ^ /s.html break;
${add(hidden)}
  }
  location ~ ^/(feedback|waitlist)/ {
    try_files $uri $uri.html =404;
${add({ 'X-Robots-Tag': 'noindex, nofollow', ...page })}
  }
${redirects.map(([from, to]) => `  location = ${from} { return 301 ${to}; }`).join('\n')}
  location = /_headers { return 404; }
  location = /_redirects { return 404; }
  location / {
    try_files $uri $uri.html $uri/index.html =404;
${add(page)}
  }
}
`);
console.log(`hosting files written, ${styles.size} stylesheet fingerprint(s)`);
