# 0012: Where the web app lives

28 December 2026. Replaces the plan of a second Cloudflare project at `app.resow.lensor.tech`.

The web app is at `resow.lensor.tech/app/`, part of the website's own Cloudflare project. One push to `main` publishes both, and nothing has to be set up. **The app must never move:** a browser keeps records for one address, so at a new address people would find it empty.

`website/wrangler.jsonc` builds the site, then `website/scripts/app.sh` fetches Flutter, builds the app and puts it in `dist/app`. If either fails, nothing is published and the last version stays.

- The app needs its own headers, in `app/web/_headers`. `website/scripts/hosting.mjs` adds `/app` to them and takes the website's stricter ones off there. This is done for Cloudflare only.
- Cloudflare sends `/app/index.html` on to `/app/`. A browser won't open a stored page that was sent on, so `sw.js` stores a clean copy.
- Pages carry `no-transform`, or Cloudflare may add its own scripts. Large files leave it out, so that they still travel compressed.
- Other sites may not show Resow inside a frame.
- The website and the app share an address, so a script on the website could reach the app's records. The website has one small script of its own, `website/public/site.js`. It touches one stored value, `resow-site-look`, and never the app's. The security policy allows no other script, and `npm run check` fails if this one uses any other storage or sends anything. Pages under `/s`, where a shared link holds a key, have no script at all.
