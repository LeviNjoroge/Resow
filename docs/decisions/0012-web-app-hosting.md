# 0012: Where the web app lives

27 December 2026.

`app.resow.lensor.tech` is a second Cloudflare Worker with files only, apart from the website. A mistake in one cannot take the other down, and records in a browser belong to one address, so the app must never move.

**Setting it up, once.** Cloudflare, Workers & Pages, Create, import `LeviNjoroge/Resow`:

| | |
|---|---|
| Project name | `resow-app` |
| Production branch | `main`, with builds for other branches off |
| Root directory (Path) | `app` |
| Build command | empty |
| Deploy command | `npx wrangler deploy` |

`app/wrangler.jsonc` does the rest: it runs `tool/cloudflare_build.sh`, which fetches Flutter and builds, and it connects the address. From a clean copy that took about two minutes here.

**Choices in the two files**

- `html_handling: none`. Otherwise Cloudflare sends `/index.html` to `/`, and a page that was redirected cannot be opened offline.
- Pages carry `no-transform`, or Cloudflare may add its own scripts. The privacy policy promises none, and `sw.js` refuses a page that was changed. Large files leave it out, so that they still travel compressed.
- Other sites may not show Resow inside a frame.
- No preview addresses: each one would be a separate, forgotten place for records.

Checked in Cloudflare's local server: the headers, opening offline, and that a shared link's key leaves the address.
