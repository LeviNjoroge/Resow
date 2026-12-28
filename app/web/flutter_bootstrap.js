{{flutter_js}}
{{flutter_build_config}}

// Once the app is open and has a moment to spare, keep it on this device so that
// it opens without internet. See web/sw.js. Not at the first picture: storing
// 4 MB then slows down the first taps on a phone.
addEventListener('flutter-first-frame', async () => {
  if (!('serviceWorker' in navigator)) return;
  try {
    await new Promise((done) => setTimeout(done, 3000));
    if ('requestIdleCallback' in window) {
      await new Promise((done) => requestIdleCallback(done, { timeout: 5000 }));
    }
    await navigator.serviceWorker.register('sw.js', { updateViaCache: 'none' });
    const worker = (await navigator.serviceWorker.ready).active;
    // Only this browser knows which engine files it needed.
    const seen = () =>
      worker.postMessage(performance.getEntriesByType('resource').map((e) => e.name));
    seen();
    setTimeout(seen, 5000);
    // Installed: ask the browser not to clear the records when space is short.
    if (matchMedia('(display-mode: standalone)').matches) navigator.storage?.persist?.();
  } catch (_) {
    // The app works without it, only not offline.
  }
}, { once: true });

_flutter.loader.load({
  config: {
    // For a letter or emoji that no bundled font has, Flutter would ask Google
    // for a font, which tells someone else what kind of words were typed. Ask
    // only our own address. tool/build_web.dart puts the fonts there.
    fontFallbackBaseUrl: 'assets/fallback/',
  },
});
