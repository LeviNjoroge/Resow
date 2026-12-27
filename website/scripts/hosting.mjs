// Runs after every build. Writes the same headers, redirects and rewrite for each kind of host, from one list:
//   dist/_headers, dist/_redirects   Cloudflare Pages and Netlify read these as they are
//   hosting/vercel.json              for Vercel
//   hosting/nginx.conf               for your own server
import { createHash } from 'node:crypto';
import { mkdir, readdir, readFile, rm, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { feedback } from '../src/site.config.mjs';
import { pages } from '../src/lib/pages.mjs';
import { redirects } from '../src/lib/redirects.mjs';

const root = path.resolve(import.meta.dirname, '..');
const dist = path.resolve(root, process.env.RESOW_DIST ?? 'dist');

// The only inline style on each page is its stylesheet. Its fingerprint goes in the security policy.
const styles = new Set();
let all = '';
for (const f of (await readdir(dist, { recursive: true })).filter((x) => x.endsWith('.html'))) {
  const html = await readFile(path.join(dist, f), 'utf8');
  all += html;
  for (const [, css] of html.matchAll(/<style[^>]*>([\s\S]*?)<\/style>/g))
    styles.add(`'sha256-${createHash('sha256').update(css).digest('base64')}'`);
}
// Astro leaves a React runtime and full-size originals behind that no page uses.
for (const f of await readdir(path.join(dist, '_astro')))
  if (!f.endsWith('.woff2') && !all.includes(f)) await rm(path.join(dist, '_astro', f));

// The feedback form may be sent to one address, which then returns people to this site. With no form, nowhere.
const form = feedback.endpoint ? `'self' ${new URL(feedback.endpoint).origin}` : "'none'";
// No script-src, so no script can ever run. connect-src lets Lighthouse read robots.txt from the page.
const csp = ["default-src 'none'", "img-src 'self'", "connect-src 'self'", "font-src 'self'", `style-src 'self' ${[...styles].join(' ')}`,
  "base-uri 'none'", `form-action ${form}`, "frame-ancestors 'none'", 'upgrade-insecure-requests'].join('; ');

const everywhere = {
  'Content-Security-Policy': csp,
  'Strict-Transport-Security': 'max-age=31536000',
  'X-Content-Type-Options': 'nosniff',
  'Referrer-Policy': 'no-referrer',
  'Cross-Origin-Opener-Policy': 'same-origin',
  'Permissions-Policy': 'camera=(), geolocation=(), microphone=(), payment=(), usb=()',
};
const page = { 'Cache-Control': 'public, max-age=0, must-revalidate' };
const hidden = { 'X-Robots-Tag': 'noindex, nofollow', 'Cache-Control': 'no-store' };
const rules = [
  ['/*', everywhere],
  ['/_astro/*', { 'Cache-Control': 'public, max-age=31536000, immutable' }],
  ['/previews/*', { 'Cache-Control': 'public, max-age=86400' }],
  ['/preview.png', { 'Cache-Control': 'public, max-age=86400' }],
  ...pages.map((p) => [p.path, page]),
  ['/feedback/*', { 'X-Robots-Tag': 'noindex, nofollow', ...page }],
  ['/s', hidden],
  ['/s/*', hidden],
];

const block = ([p, h]) => `${p}\n${Object.entries(h).map(([k, v]) => `  ${k}: ${v}`).join('\n')}`;
await writeFile(path.join(dist, '_headers'), rules.map(block).join('\n\n') + '\n');
await writeFile(path.join(dist, '_redirects'), redirects.map(([from, to]) => `${from} ${to} 301\n`).join('') + '/s/* /s 200\n');

if (process.env.RESOW_DIST) process.exit(); // a test copy leaves the real files alone
await mkdir(path.join(root, 'hosting'), { recursive: true });
await writeFile(path.join(root, 'hosting/vercel.json'), JSON.stringify({
  cleanUrls: true,
  trailingSlash: false,
  outputDirectory: 'dist',
  headers: rules.map(([p, h]) => ({ source: p.replace('*', '(.*)'), headers: Object.entries(h).map(([key, value]) => ({ key, value })) })),
  redirects: redirects.map(([source, destination]) => ({ source, destination, permanent: true })),
  rewrites: [{ source: '/s/(.*)', destination: '/s' }],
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
  gzip_types text/css image/svg+xml application/xml text/plain;

  location /_astro/ {
${add({ 'Cache-Control': 'public, max-age=31536000, immutable' })}
  }
  location ~ ^/s(/|$) {
    access_log off; # shared links are never written to a log
    rewrite ^ /s.html break;
${add(hidden)}
  }
  location ^~ /feedback/ {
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
