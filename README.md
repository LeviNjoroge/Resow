# Resow

A free, private ministry app for Jehovah's Witnesses. It helps publishers remember return visits and Bible studies without writing notes at the door.

Resow is unofficial. It is not affiliated with or endorsed by the Watch Tower Bible and Tract Society of Pennsylvania.

> **Name:** Resow, pronounced "ree-so". It means to sow seed again, and here it means going back to someone to continue a Bible conversation. Use it as a verb in the app: "Time to resow with Mary."
>
> Checked on 25 December 2026: no app called Resow turned up in Google Play or the US App Store, and no exact trademark in the WIPO, US or Australian searches. The closest was "Sud Resow" in France, for building work. A Spanish-language technology company also trades as Resow (resowsolutions.com). Check again just before publishing, because the Android package ID cannot be changed afterwards.

## Status

The app, the website and the server part are built. The version is in `app/pubspec.yaml`. The website offers the Android app as a file and the web app at `/app/`. Resow is not in Google Play: the listing comes later, probably with version 2.0.

`docs/PRD.md` says what to build, and `docs/decisions/` what was decided along the way. This README covers how to run, test and build it.

## What is in this repository

```text
resow/
├── app/              Flutter app: Android and progressive web app
│   ├── lib/
│   │   ├── core/     theme, routing, records, encryption, reminders, widgets
│   │   ├── features/ today, people, log_visit, map, schedule, more,
│   │   │             sharing, backup, lock, welcome, web_app
│   │   └── main.dart
│   ├── test/         unit and widget tests
│   ├── dev/          previews and a trial, on invented people. Never shipped
│   └── tool/         scripts that build and generate
├── supabase/         migrations and Edge Functions for shares and web push
├── design-system/    colours, type, spacing, fonts and components
├── brand/            logo, app icons and browser icons
├── legal/            public pages: privacy, terms, notices, your details
├── compliance/       private: checklist, impact assessment, Play answers, letter
├── website/          marketing site: Astro with React components, static
├── promo/            source of the tutorial video. See promo/README.md
├── .github/          the automatic checks, and the build of the Android file
├── docs/
│   ├── PRD.md                   what to build
│   ├── TRD.md                   how it is built
│   ├── APP_FLOW.md              screens, flows and errors
│   ├── UI_UX_BRIEF.md           principles, screens, references
│   ├── BACKEND_SCHEMA.md        phone and Supabase databases
│   ├── IMPLEMENTATION_PLAN.md   order of work and gates
│   └── decisions/    one short note per major decision
├── PROMPT.md         build prompt for an AI coding assistant
├── PROMPT-UPDATE.md  later changes: Supabase, design system, 21st.dev
├── PROMPT-DESIGN-FIXES.md  simplify the first screens
└── README.md
```

## Design principle: keep it minimal

Resow should feel like a well-made Apple app: calm, modern and premium, with nothing on screen that does not earn its place.

- Five tabs, and one main action per screen.
- Follow the [Resow design system](https://claude.ai/artifact/8GLf4KvaegEyNUUU1CoaFC), also saved in `design-system/`.
- One accent colour at a time, on neutrals of the same hue. Users can choose Green, Brown, Blue, Purple or Pink, in light or dark.
- Generous space, few dividing lines and no decoration for its own sake.
- Optional fields stay hidden until the user wants them.
- Before adding anything to a screen, ask what can be removed instead.

## Rules that must not break

1. Records leave the device only when the user shares or exports them.
2. There is no login at launch; it is planned for version 2. There is no advertising and no usage analytics.
3. The relay never receives a decryption key or readable personal data.
4. The web push service stores a delivery address and a time, never a name.
5. Crash logs never contain personal details. Notifications may show a name, looked up on the device, but never an address or notes. A setting hides names.
6. No artwork, text or publications are copied from jw.org or JW Library. Users type titles or add links themselves.
7. The app never asks for background location.

## Setup

You need Git, Flutter 3.50.4, Android Studio for the Android SDK, Java 17, and a real Android phone. Borrow an iPhone to test the web app. A Mac is not needed until there is an App Store version.

```bash
flutter doctor
cd app
flutter pub get
flutter run
```

The generated code is in Git. After changing a database table, run `app/tool/schema.sh`.

Run the web version with `flutter run -d chrome`. Notifications and install behaviour need a release build served over HTTPS.

The website needs Node 22.23.4 or later:

```bash
cd website
npm ci
npm run dev
```

## Build

| What | How |
| --- | --- |
| Web app | `dart run tool/build_web.dart` in `app/`, never `flutter build web` alone. See `app/README.md` |
| Android app, to try on a phone | `flutter build apk` in `app/`. Without the signing key it is signed with the debug key |
| Android app, for the website | The GitHub workflow **Android app for the website**. See `docs/decisions/0011-android-download.md` |
| Website | `npm run build` in `website/`. See `website/README.md` |

Without the Supabase values under [Configuration](#configuration), the app works, but sharing and web reminders are off.

A push to `main` publishes the website and the web app together, through Cloudflare. See `docs/decisions/0012-web-app-hosting.md`.

## Web addresses

| Address | Use |
| --- | --- |
| `resow.lensor.tech` | Marketing website and shared links |
| `resow.lensor.tech/app/` | Web app |
| Standard Supabase project address | Sharing and web push. A custom address is a paid extra |

The first two are one Cloudflare project, so they need one DNS record. Serve them all over HTTPS.

Treat the web app's address as permanent. Browsers tie saved records to the address, so moving it later would leave users with an empty app until they import a backup. The Android package ID is `tech.lensor.resow`. It cannot be changed after publishing.

## Configuration

| Name | Used by | Purpose |
| --- | --- | --- |
| `SUPABASE_URL` | App | Address of the Supabase project |
| `SUPABASE_PUBLISHABLE_KEY` | App | Public key for calling Edge Functions |
| Supabase secret key | Supabase only | Never put it in the app, the website or Git |
| `SHARE_HASH_KEY` | Supabase only | Secret of the share functions, at least 32 random characters. Scrambles callers' addresses |
| `PUSH_PUBLIC_KEY` | Web app | Public key for web push |
| `MAP_TILES`, `MAP_CREDIT`, `MAP_TILES_DARK` | App | Optional: another map server than OpenStreetMap's. See `docs/decisions/0007-map.md` |

The other server keys, with the private key for web push, are made and kept by the database in Vault. Never replace them: see `docs/decisions/0008-reminders-and-hour-goals.md`. The domain of shared links, `resow.lensor.tech`, is set in `app/lib/features/sharing/share_link.dart`.

Pass app values with `--dart-define`. Anything compiled into the app can be read by others, so never put a secret there. Keep `.env` files and the Android signing key out of Git. Back up the signing key somewhere safe.

## AI build tools

### Slash-command plugins for Claude Code

Install the official Flutter plugin first. It includes the Dart and Flutter MCP server, so do not add that server a second time by hand.

```bash
claude plugin install dart-and-flutter@anthropic-plugin-directory
claude plugin install figma@claude-plugins-official
claude plugin install frontend-design@claude-plugins-official
claude plugin list
```

| Plugin | Use it for |
| --- | --- |
| Dart and Flutter | The whole app |
| Figma | Turning agreed designs into code |
| Frontend Design | The marketing website only |
| Very Good AI Flutter (optional) | A Flutter consultancy's practices and automatic code checks |

To try the optional one:

```bash
claude plugin marketplace add anthropics/claude-plugins-community
claude plugin install very-good-ai-flutter-plugin@claude-community --scope project
```

Inside a session, type `/plugin` to manage plugins and `/` to see available commands. Read what a plugin does before installing it, because it can run commands on your computer.

### Design and server tools

```bash
npx @21st-dev/cli@latest init --client claude
```

21st.dev needs an API key. Follow its [setup page](https://21st.dev/mcp.md) if the command has changed. For Supabase, use its [MCP guide](https://supabase.com/docs/guides/getting-started/mcp) and connect the test project only.

### MCP servers

Use this list with other AI tools, or for servers the plugins do not include. Add only what is needed.

| Tool | Purpose |
| --- | --- |
| Dart and Flutter MCP | Code errors, tests and inspecting the running app |
| Figma MCP | Reading the agreed design |
| Context7 (optional) | Current package documentation |

A client that takes a standard MCP configuration can start the Dart server like this:

```json
{
  "mcpServers": {
    "dart": { "command": "dart", "args": ["mcp-server"] }
  }
}
```

If you skip the Figma plugin, add its server to Claude Code directly:

```bash
claude mcp add --scope user --transport http figma https://mcp.figma.com/mcp
```

Use invented people in every design, test and AI session. Never paste a real householder's details into any of these tools.

## Search and discovery (SEO)

The PRD holds the reasons. The pages the site has now are in `docs/decisions/website.md`. This section is the working reference.

**Home page tags**

```html
<title>Resow: Return Visit App for Jehovah's Witnesses</title>
<meta name="description" content="Remember every return visit and Bible study without writing at the door. Resow keeps your notes private, works offline and lets a friend cover a visit.">
<link rel="canonical" href="https://resow.lensor.tech/">
<meta property="og:title" content="Resow: Return Visit App for Jehovah's Witnesses">
<meta property="og:description" content="Remember every return visit and Bible study without writing at the door. Resow keeps your notes private, works offline and lets a friend cover a visit.">
<meta property="og:image" content="https://resow.lensor.tech/preview.png">
<meta property="og:url" content="https://resow.lensor.tech/">
<meta property="og:type" content="website">
<meta name="twitter:card" content="summary_large_image">
```

**App details for search engines**

```html
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "MobileApplication",
  "name": "Resow",
  "url": "https://resow.lensor.tech/",
  "operatingSystem": "Android, iOS (web app)",
  "applicationCategory": "LifestyleApplication",
  "description": "Remember every return visit and Bible study without writing at the door. Resow keeps your notes private, works offline and lets a friend cover a visit.",
  "offers": { "@type": "Offer", "price": "0", "priceCurrency": "USD" }
}
</script>
```

Google needs a real rating or review before it shows a rich app result. Add one only when it exists, and never invent it.

**robots.txt for `resow.lensor.tech`**

```text
User-agent: *
Allow: /

Sitemap: https://resow.lensor.tech/sitemap.xml
```

This lets in Google, Bing and the AI search crawlers (OAI-SearchBot, Claude-SearchBot, PerplexityBot). Check that the hosting provider's bot protection does not block them. Google does not need an `llms.txt` file.

**Keep these out of search**

- Shared-link pages and `/app/`: send the header `X-Robots-Tag: noindex, nofollow`. Do not also block them in `robots.txt`, or crawlers will never see the header.
- Shared-link pages must not show a name or load third-party scripts, because the decryption key is in the page address. Send `Referrer-Policy: no-referrer` too.

**Google Play listing drafts**, for later, probably with version 2.0

| Field | Text | Length |
| --- | --- | --- |
| Title | Resow: Return Visits & Studies | 30 of 30 |
| Short description | Private return visit and Bible study notes for Jehovah's Witnesses, offline. | 76 of 80 |

Do not use ALL CAPS, emojis, "best", "#1", "new", prices, competitors' names or repeated keywords in the listing.

**SEO checklist**

- [ ] Each page has its own title, description, main heading, canonical address and preview image
- [ ] All text is in the page source, without JavaScript
- [ ] Sitemap submitted to Google Search Console and Bing Webmaster Tools
- [ ] Largest content appears within 2.5 seconds on a low-cost phone
- [ ] Structured data passes Google's Rich Results Test
- [ ] Shared-link pages and the web app return `noindex`
- [ ] lensor.tech links to Resow
- [ ] Pioneer hour figures checked against jw.org, with the date checked
- [ ] Every page says Resow is unofficial
- [ ] Search Console and Play Console reviewed monthly

## Tests

```bash
cd app
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

The screens are tested with Flutter's own widget tests, in `app/test/`. For the website:

```bash
cd website
npm run check
```

GitHub runs all of these on every push, in `.github/workflows/checks.yml`. A push that changes only `docs/`, `compliance/`, this file or a prompt is left out.

Before each release, check these by hand:

- [ ] Update from the previous version and confirm no record is lost
- [ ] Export, uninstall, reinstall and import
- [ ] Log a visit and drop a pin in airplane mode
- [ ] Reminders arrive one day before and one hour before, including after a restart
- [ ] The nudge arrives one hour after the planned time, and does not arrive if the visit is already logged
- [ ] Changing the phone's time zone does not break planned visits
- [ ] Share, cancel, expire, cover and hand back between two phones
- [ ] The relay deletes a package after it is collected
- [ ] Large text, dark mode and a screen reader on the main screens
- [ ] The web app installs on a real iPhone, reopens offline and keeps its records

## Costs

| Item | Cost |
| --- | --- |
| Google Play registration | US$25, once |
| Apple Developer Program | US$99 a year, only for an App Store version |
| Web address | No extra cost: subdomains of lensor.tech, which must stay renewed |
| Supabase | Free for development. From US$25 a month for launch, because free projects pause after a week without activity |
| Map | Free: OpenStreetMap's own server, without a guarantee |

Prices were checked in December 2026.

## Release checklist

The points about Google Play wait for the listing.

- [ ] Final name chosen and checked in both stores
- [ ] Everything in `compliance/README.md` ticked, with no blanks left in `legal/`
- [ ] Privacy policy published, and reachable under More, About
- [ ] Google Play Data safety form matches what the app does
- [ ] Android's automatic cloud backup is turned off for the app
- [ ] Closed test finished with 12 testers for 14 days, if the Play account requires it
- [ ] Registration question answered by Kenya's data commissioner's office
- [ ] Donation button is on the website, not in the Android app, unless Google confirms it is allowed
- [ ] Website and store pages say the app is unofficial

## Testing the server schema

```bash
cd supabase/tests
npm install --no-save @electric-sql/pglite
for test in *.test.mjs; do node "$test"; done
```

This runs the migrations and the functions on a temporary test database. Two more tests need Deno, and each says at the top how to run it. None of this replaces testing on a real Supabase project.
