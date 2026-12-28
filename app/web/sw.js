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
  // Cloudflare sends /app/index.html on to /app/, and a browser will not open a page that was sent on.
  await cache.put(path, answer.redirected ? new Response(await answer.blob(), { headers: answer.headers }) : answer);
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

// Reminders. The message holds only a random ref: the words are looked up here,
// where lib/core/reminders/browser_push.dart put them. Change both together.
const store = (name, mode, ask) => new Promise((resolve, reject) => {
  const open = indexedDB.open('resow-reminders', 1);
  open.onupgradeneeded = () => {
    open.result.createObjectStore('waiting', { keyPath: 'ref' });
    open.result.createObjectStore('state');
  };
  open.onerror = reject;
  open.onsuccess = () => {
    const request = ask(open.result.transaction(name, mode).objectStore(name));
    request.onerror = reject;
    request.onsuccess = () => {
      open.result.close();
      resolve(request.result);
    };
  };
});

self.addEventListener('push', (event) => {
  event.waitUntil((async () => {
    let found;
    try {
      found = await store('waiting', 'readonly', (rows) => rows.get(event.data.json().ref));
    } catch (_) {
      // Browsers insist that something is shown, so say what is always true.
    }
    await self.registration.showNotification(found?.title ?? 'Resow', {
      body: found?.body ?? 'Open Resow to see your visits.',
      tag: found?.plan ?? 'resow',
      data: found?.payload,
      icon: 'icons/Icon-192.png',
    });
  })());
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil((async () => {
    const payload = event.notification.data;
    if (payload) await store('state', 'readwrite', (rows) => rows.put(payload, 'tapped'));
    const [tab] = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    if (!tab) return self.clients.openWindow('./');
    tab.postMessage('tapped');
    return tab.focus();
  })());
});
