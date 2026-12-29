// The website's only script. It does four things, all on this device: remembers dark mode, picks the visitor's
// kind of device on /install, starts the video, and brings things in as you scroll. It sends nothing.
// The web app at /app/ keeps people's records at this same address. Touch no stored value but KEY.
(() => {
  const KEY = 'resow-site-look';
  const root = document.documentElement;
  const all = (s) => [...document.querySelectorAll(s)];

  // Light unless the visitor chose dark. Only that choice is ever stored.
  let dark = false;
  const read = () => { try { dark = localStorage.getItem(KEY) === 'dark'; } catch { /* storage is off */ } };
  const paint = () => {
    root.dataset.look = dark ? 'dark' : 'light';
    all('meta[name=theme-color]').forEach((m) => { m.content = m.dataset[root.dataset.look]; });
    all('.look').forEach((b) => b.setAttribute('aria-checked', dark));
  };
  read();
  paint();

  // The browser says what kind of device this is. An iPad says it is a Mac, but a Mac has no touch screen.
  const agent = navigator.userAgent;
  const mine = /Android/i.test(agent) ? 'android'
    : /iPhone|iPad|iPod/.test(agent) || (/Mac/.test(agent) && navigator.maxTouchPoints > 1) ? 'iphone' : 'computer';
  const asked = () => ({ '#android': 'android', '#waitlist': 'android', '#iphone': 'iphone', '#computer': 'computer' })[location.hash];
  const show = (device) => {
    root.dataset.device = device;
    all('.devices a').forEach((a) => (a.hash === `#${device}` ? a.setAttribute('aria-current', 'true') : a.removeAttribute('aria-current')));
  };
  show(asked() ?? mine);
  addEventListener('hashchange', () => asked() && show(asked()));
  addEventListener('pageshow', (e) => { if (e.persisted) { read(); paint(); } });

  const turn = async (e) => {
    const spot = e.currentTarget.getBoundingClientRect();
    dark = !dark;
    try { if (dark) localStorage.setItem(KEY, 'dark'); else localStorage.removeItem(KEY); } catch { /* storage is off */ }
    // Fetch the other pictures that are in view first, but don't keep anybody waiting for them.
    const near = all(dark ? '.by-night img' : '.by-day img').filter((i) => {
      const r = i.closest('.screen').getBoundingClientRect();
      return r.bottom > 0 && r.top < innerHeight;
    });
    near.forEach((i) => { i.loading = 'eager'; });
    await Promise.race([Promise.allSettled(near.map((i) => i.decode())), new Promise((r) => { setTimeout(r, 400); })]);
    if (!document.startViewTransition) { paint(); return; }
    // The new look spreads from the middle of the button.
    root.style.setProperty('--x', `${spot.left + spot.width / 2}px`);
    root.style.setProperty('--y', `${spot.top + spot.height / 2}px`);
    root.dataset.turning = '';
    document.startViewTransition(paint).finished.finally(() => { delete root.dataset.turning; });
  };

  document.addEventListener('DOMContentLoaded', () => {
    paint();
    show(root.dataset.device);
    all('.look').forEach((b) => b.addEventListener('click', turn));
    all('a[href="/install"]').forEach((a) => { a.href = `/install#${mine}`; });
    all('.devices a').forEach((a) => a.addEventListener('click', (e) => {
      e.preventDefault();
      root.dataset.chosen = '';
      history.replaceState(null, '', a.hash);
      show(a.hash.slice(1));
    }));

    // Our button starts the video, and then the browser's own controls take over.
    const film = document.querySelector('.film video');
    if (film) {
      film.controls = false;
      document.querySelector('.play').addEventListener('click', (e) => {
        e.currentTarget.hidden = true;
        film.controls = true;
        film.focus();
        // On a phone the page is too narrow to read the film. iPhones fill the screen by themselves.
        if (mine === 'android' && innerWidth < 768 && film.requestFullscreen) film.requestFullscreen().catch(() => { /* then in the page */ });
        film.play().catch(() => { /* the controls are there to try again */ });
      });
    }

    // Only what is still below the screen waits, and only once something is there to bring it in.
    if (!('IntersectionObserver' in window)) return;
    const seen = new IntersectionObserver((list) => list.forEach((e) => {
      if (!e.isIntersecting) return;
      e.target.classList.remove('wait');
      seen.unobserve(e.target);
    }), { rootMargin: '0px 0px -10%' });
    const below = all('[data-in]').filter((e) => e.getBoundingClientRect().top > innerHeight);
    below.forEach((e) => seen.observe(e));
    below.forEach((e) => e.classList.add('wait'));
  });
})();
