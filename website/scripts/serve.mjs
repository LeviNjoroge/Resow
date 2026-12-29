// Serves dist/ the way the real host will: it reads dist/_headers and dist/_redirects, and compresses text.
import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { brotliCompressSync, gzipSync } from 'node:zlib';

const types = { html: 'text/html; charset=utf-8', css: 'text/css', js: 'text/javascript', svg: 'image/svg+xml', xml: 'application/xml', txt: 'text/plain; charset=utf-8', png: 'image/png', avif: 'image/avif', webp: 'image/webp', woff2: 'font/woff2', mp4: 'video/mp4', vtt: 'text/vtt; charset=utf-8', json: 'application/json', apk: 'application/vnd.android.package-archive' };

export async function start(port = 4321, dist = path.resolve(import.meta.dirname, '../dist')) {
  const rules = (await readFile(path.join(dist, '_headers'), 'utf8')).trim().split('\n\n').map((b) => {
    const [where, ...lines] = b.split('\n');
    return [where, lines.map((l) => { const i = l.indexOf(':'); return i < 0 ? [l.trim(), ''] : [l.slice(0, i).trim(), l.slice(i + 1).trim()]; })];
  });
  const rewrites = (await readFile(path.join(dist, '_redirects'), 'utf8')).trim().split('\n').map((l) => l.split(/\s+/));
  const match = (rule, url) => { const [a, b] = rule.split('*'); return b === undefined ? url === rule : url.startsWith(a) && url.endsWith(b); };
  const cache = new Map();
  const server = createServer(async (req, res) => {
    const url = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    for (const [where, list] of rules) if (match(where, url)) for (const [k, v] of list) k.startsWith('! ') ? res.removeHeader(k.slice(2)) : res.setHeader(k, v);
    const moved = rewrites.find(([from, , status]) => /^30/.test(status) && match(from, url));
    if (moved) { res.writeHead(Number(moved[2]), { Location: moved[1] }).end(); return; }
    const target = rewrites.find(([from]) => match(from, url))?.[1] ?? url;
    const tries = target === '/' ? ['/index.html'] : [target, `${target}.html`];
    let body, file;
    for (file of tries) {
      const full = path.join(dist, file);
      if (!full.startsWith(dist + path.sep) || /\/_(headers|redirects)$/.test(full)) break;
      body = await readFile(full).catch(() => null);
      if (body) break;
    }
    if (!body) { file = '/404.html'; res.statusCode = 404; body = await readFile(path.join(dist, file)); }
    const type = types[file.split('.').pop()] ?? 'application/octet-stream';
    res.setHeader('Content-Type', type);
    if (/text|xml/.test(type)) {
      const br = /\bbr\b/.test(req.headers['accept-encoding'] ?? '');
      const key = file + br;
      if (!cache.has(key)) cache.set(key, br ? brotliCompressSync(body) : gzipSync(body));
      if (br || /gzip/.test(req.headers['accept-encoding'] ?? '')) { body = cache.get(key); res.setHeader('Content-Encoding', br ? 'br' : 'gzip'); }
    }
    // In parts, as worker/films.js does at Cloudflare.
    if (type === 'video/mp4') {
      res.setHeader('Accept-Ranges', 'bytes');
      const [, from, to] = /^bytes=(\d+)-(\d*)$/.exec(req.headers.range ?? '') ?? [];
      if (from) {
        const last = to ? Math.min(Number(to), body.length - 1) : body.length - 1;
        res.statusCode = 206;
        res.setHeader('Content-Range', `bytes ${from}-${last}/${body.length}`);
        body = body.subarray(Number(from), last + 1);
      }
    }
    res.end(body);
  });
  await new Promise((r) => server.listen(port, '127.0.0.1', r));
  return server;
}

if (process.argv[1] === import.meta.filename) {
  const port = Number(process.env.PORT ?? 4321);
  await start(port, process.env.RESOW_DIST);
  console.log(`http://localhost:${port}`);
}
