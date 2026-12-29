# Resow website

The site for https://resow.lensor.tech. React components, turned into plain HTML by [Astro](https://astro.build) when you build. One small script of our own, [public/site.js](public/site.js), runs in the browser. Why it is built this way is in [docs/decisions/website.md](../docs/decisions/website.md).

## Run it

You need Node 22.23.4 or later.

```bash
npm install
npm run dev            # edit with live reload
npm run check          # build, then check every page, three times: as it is, with everything switched on, and with the Android file
npm run preview        # serve the built site at http://localhost:4321, with the real headers
npm run check:launch   # as it is only, but fails while a legal page still has a blank
```

The finished site is `dist/`. Always make it with `npm run build` or `npm run check`, never `astro build` alone, because the last step writes the security headers.

## The pages

| Page | Job |
| --- | --- |
| `/` | Introduces Resow and leads to installing it |
| `/install` | Short steps for Android, iPhone or iPad, and a computer |
| `/feedback` | The form, once it is switched on, and its three answer pages |
| `/waitlist/*` | The three answers to the Google Play waitlist form on `/install`. Not in search |
| `/privacy`, `/terms`, `/notices`, `/your-details` | The words in `legal/` |
| `/s` | Opened by the app's share links. No script, and always light |
| `/404` | Anything else |

Addresses that were removed are in [src/lib/redirects.mjs](src/lib/redirects.mjs) and lead to the nearest page. `npm run check` fails if a page is added without adding it to the agreed list in `scripts/check.mjs`, or if the home page grows past 280 words.

## The script

`public/site.js` is the only script, and `npm run check` fails if a page holds any other. It is under 6 KB and sends nothing.

- **Dark mode.** Everybody starts with light. The switch in the header stores the word `dark` in the browser's local storage, under `resow-site-look`. Going back to light removes it. Nothing else is stored.
- **The visitor's device.** It reads the browser's own description of itself, on the device, to point Install at `/install#android`, `#iphone` or `#computer` and to show that part first.
- **The video.** Our button starts it, on the whole screen on an Android phone, and then the browser's own controls take over.
- **Motion.** Mark something with `data-in` and it comes in when it is scrolled to. Things that overlap must share one `data-in`, so they fade as one. Move only `transform` and `opacity`.

The page must work without it: everything is visible, `/install` shows all three devices, and the dark mode switch is not shown. The web app at `/app/` keeps its records at the same address, so the script may touch no other stored value.


## The switches

Everything that changes at release is in [src/site.config.mjs](src/site.config.mjs). The Android app and the web app can come out on different days.

To see the site with everything on: `RESOW_CHECK=open RESOW_DIST=.check/dist npm run build`, then `RESOW_DIST=.check/dist npm run preview`.

| Setting | While empty | Once set |
| --- | --- | --- |
| `release.android` | "The Android app isn't out yet", and the waitlist form | "Install from Google Play" on `/install`, no waitlist, and a link for people who open a shared link |
| `release.apk` | "The file isn't ready yet" | The Android file, first on `/install`, for as long as `release.android` is empty: [how](../docs/decisions/0011-android-download.md) |
| `release.webApp` | "The link will be here" | "Open the web app" in the steps for every device |
| `feedback.endpoint` | "Feedback opens when Resow is released", and no form | The form on `/feedback` |
| `waitlist.endpoint` | "Coming soon" under Google Play, and no form | The waitlist form, until `release.android` is set. `npm run check` fails until the privacy policy mentions the waitlist |
| `donate` | Nothing | "Buy me a coffee" in the footer |

**Before switching feedback on:**

1. Add the approved feedback row to `legal/privacy-policy.md` and `compliance/data-register.md`. `npm run check` fails until the policy mentions feedback.
2. Run the migration `supabase/migrations/20261227174350_feedback.sql`, and check that the hourly `purge_expired` job runs.
3. Run the migration `supabase/migrations/20261227210000_server_keys.sql`. It makes the key that scrambles callers' addresses, in Vault.
4. Add `[functions.submit-feedback]` with `verify_jwt = false` to `supabase/config.toml`, then deploy the function.
5. Set `feedback.endpoint`, build, and send one real message from the site.

To deal with a message, change its `status` to `handled`. The next hourly clean-up deletes it.

## Change something

- **Words:** `src/content/`. Titles, descriptions and dates: `src/lib/pages.mjs`. Change `updated` when you change a page.
- **Legal pages:** edit `../legal/*.md`, never this folder. Then update the page's `updated` and `hash` in `src/lib/pages.mjs`. The check tells you if you forget.
- **Pictures of the app:** there are four: `today`, `place`, `log-visit` and `covering`. Replace `screens/<name>.png` and `<name>-dark.png` (1170 x 2532). In `screens/screens.json` set `kind` to `screenshot` and make `alt` describe the new picture. Once all four are screenshots, the line under the first one changes by itself. Then run the link previews again, because the home preview shows `today`.
- **The video:** `films/tutorial.mp4`, its captions, and the picture shown before it plays. [promo/](../promo/README.md) makes them, and says how to make the copy for the website. Change `seconds` and `published` in `src/lib/films.ts` with it.
- **Colours:** they come from `../design-system/project/tokens.json`.
- **Link previews:** `npm install --no-save playwright && npm run images`.

## Put it online

`npm run build` writes the same rules, redirects included, for three kinds of host. Check the live headers after the first deployment.

| Host | Uses | Tried so far |
| --- | --- | --- |
| Cloudflare Workers (recommended) | `wrangler.jsonc`, `dist/_headers` and `dist/_redirects` | In Cloudflare's local server, `wrangler dev` |
| Cloudflare Pages | `dist/_headers` and `dist/_redirects` | In Cloudflare's local server, `wrangler pages dev` |
| Vercel | `vercel.json`, then `.vercel/output`, made by the build | The routes pass Vercel's validator. Never deployed |
| Your own server | `hosting/nginx.conf` | No |

Cloudflare is recommended because lensor.tech already uses its DNS. Vercel's free plan is only for personal or non-commercial use, may use what you upload to train AI unless you opt out, and keeps the address of each request, shared links included, in its logs for an hour. (Read on 27 December 2026.)

**Cloudflare Workers settings:** name `resow`, production branch: the one to publish, root directory `website`, build command empty, deploy command `npx wrangler deploy`. `wrangler.jsonc` does the rest, and builds the site first. Keep that file: without it, Cloudflare guesses, adds its own Astro adapter, and the build fails.

**Cloudflare Pages settings:** the same branch and root directory, build command `npm run build`, output directory `dist`, no framework preset.

Then add the custom domain `resow.lensor.tech`. Cloudflare hides email addresses behind a script, which this site's security policy stops, so the build marks each email link to be left alone.

**Vercel settings:** root directory `website`, and keep "Include source files outside of the Root Directory" on, because the build reads `legal/`, `brand/` and `design-system/`. The rest is in `vercel.json`.

Any other host must do these six things:

1. Serve `/privacy` from `privacy.html`, with no redirect, and `404.html` with status 404.
2. Serve `s.html` for every address under `/s/`, without changing the address, and keep those requests out of the logs. The code after `#` never reaches a server.
3. Send the headers in `dist/_headers`. The security policy changes with each build.
4. Compress text, with Brotli if possible.
5. Redirect the addresses in `dist/_redirects`.
6. Send `/films/` in parts when asked (`Range`). iPhones play no video otherwise. Cloudflare's own file server doesn't, so `worker/films.js` does it there. nginx does it by itself. Vercel is untested.

Then:

- `/app/` must send `X-Robots-Tag: noindex, nofollow` on every page. Do not block it in `robots.txt`, or search engines will never see that header.
- Android opens shared links in the app only if `/.well-known/assetlinks.json` exists. It needs the fingerprint of the app's signing key, so it is not here yet.
- Submit `https://resow.lensor.tech/sitemap.xml` in Google Search Console.
