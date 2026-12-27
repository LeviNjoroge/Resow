// Opens Resow without internet. tool/build_web.dart fills in the two values.
//
// Every stored file is checked against its checksum, so files from two versions
// can never mix. A new version waits until every Resow tab is closed: it never
// changes under someone who is writing. Records are not kept here.
const VERSION = '{{version}}';
const FILES = {}; // path: [checksum, needed at the start]

const scope = self.registration.scope;
const cacheName = `resow-${VERSION}`;
const pathOf = (url) => (url.startsWith(scope) ? url.slice(scope.length).split(/[?#]/)[0] : null);

async function keep(cache, path) {
  if (!Object.hasOwn(FILES, path) || (await cache.match(path))) return;
  const answer = await fetch(path, { integrity: FILES[path][0], cache: 'no-cache' });
  if (!answer.ok) throw new Error('not stored');
  await cache.put(path, answer);
}

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const wanted = new Set(Object.keys(FILES).filter((path) => FILES[path][1]));
    // The files this browser used in the last version, such as its engine.
    for (const name of await caches.keys()) {
      if (!name.startsWith('resow-')) continue;
      for (const { url } of await (await caches.open(name)).keys()) wanted.add(pathOf(url));
    }
    const cache = await caches.open(cacheName);
    await Promise.all([...wanted].map((path) => keep(cache, path)));
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith('resow-') && name !== cacheName) await caches.delete(name);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('message', (event) => {
  if (!Array.isArray(event.data)) return;
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    await Promise.allSettled(event.data.map((url) => keep(cache, pathOf(String(url)))));
  })());
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;
  const path = request.mode === 'navigate' ? 'index.html' : pathOf(request.url);
  if (path === null || !Object.hasOwn(FILES, path)) return;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const kept = await cache.match(path);
    if (kept) return kept;
    try {
      await keep(cache, path);
      return (await cache.match(path)) ?? fetch(request);
    } catch (_) {
      return fetch(request);
    }
  })());
});
