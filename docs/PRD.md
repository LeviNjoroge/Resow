# Resow: PRD and build spec

Dec 25, 2026 · @Dev

## Summary

Resow is a free ministry app that helps Jehovah’s Witnesses remember the people they visit, without writing notes at the door. Records live on the phone, there is no login, and it opens ready to use.

**The problem.** Many publishers keep return visits in a notebook. Writing in front of a householder can make that person feel watched, and a notebook cannot remind anyone to go back.

**The promise.** Walk away, log the visit in seconds, and know what to say next time.

**The name.** To resow is to sow seed again. In the app it means going back to someone to continue a Bible conversation, as in “Time to resow with Mary.”

**Who it is for.** The main user is an ordinary publisher with a few return visits. Pioneers join the pilot because they will use it hardest.

**Where it launches.** Worldwide, in English, as three pieces: an Android app, a progressive web app that also serves iPhone, and a website that promotes both. The two apps share one Flutter codebase.

**What is already out there.** [FieldJoy](https://apps.apple.com/app/id6758866412) offers free return-visit, study and time tracking with no account. [As You Go](https://apps.apple.com/app/id6826398374) keeps records on the phone and shows visits on a map. Resow aims to match those basics and stand apart on three things: logging after you leave, covering a visit for a friend, and a calmer screen.

**The closest rival.** [Field Service Companion](https://returnvisits.org/) is free on Android and iPhone, encrypts records on the phone, needs no account to start and logs a visit in a few taps. Its site describes no way to share a return visit with another publisher. Cover and hand back is therefore the clearest difference Resow has, and it should lead the marketing.

## Goals

The launch succeeds if publishers stop reaching for the notebook.

- **Fast:** a visit can be logged in under 30 seconds.
- **Remembered:** every planned visit triggers its reminders. On Android they work with no internet.
- **Private:** records leave the phone only when the user shares or exports them.
- **Calm:** five tabs, one accent colour, and one main action per screen.

Resow collects no usage analytics, so the pilot is judged by talking to testers. The proposed bar is that at least 8 of 12 testers still log visits in the app after two weeks and no tester loses a record.

**Not goals:** replacing NW Publisher for congregation reports, copying content from jw.org or JW Library, managing congregation territories, or earning money.

## Release scope

**Public launch**

- Android app, progressive web app and marketing website
- People, visits, Bible studies and the teaching toolbox
- Map pins with avatars
- Reminders, the after-visit nudge, calendar, pioneer hours and a monthly summary
- Not-at-home logging and voice notes
- Sharing, cover and hand back
- Export, import and an optional app lock
- Five colour themes, each in light and dark, and four fonts

**After launch**

- Login (version 2): an optional email code to manage pending shares and web reminders from another device. It would not back up records
- An App Store version, once the yearly Apple fee is affordable
- Voice notes turned into text on the phone
- Cloud backup, only if users ask for it. For now, no records are stored in the cloud
- More languages

## Requirements

Items marked “proposed” fill a gap in the discussion and are open to change.

### People and visits

| ID | Requirement | Done when |
| --- | --- | --- |
| P1 | Save a person with name, gender, contact, address, location notes, first visit date and best time to return | Only a name or nickname is required |
| P2 | Pin the current location when there is no address | The pin saves with no internet |
| P3 | Give each person an avatar: emoji, custom emoji or uploaded photo | An emoji is the default, and the avatar shows on the map |
| P4 | Log a visit with what was discussed, what to cover next and the next visit time | It takes one screen, and every field can be skipped |
| P5 | Save sits at the bottom of the visit screen. Delete appears under it when editing a saved visit | Delete needs a long press, then a confirmation |
| P6 | A menu on each person holds Do not call, Do not return, Hand over and Share this visit | Each action can be undone from the same menu, except a share already collected and notes removed by Do not call |
| P7 | Log “Not at home” with one tap and a confirmation | Nothing is saved until it is confirmed. Day and time are saved, and after three misses at similar times the app suggests another time (proposed) |
| P8 | Hold a button to record a voice note | The recording stays on the phone, attached to that visit |

**Do not call** means the householder asked not to be visited. **Do not return** means the publisher has decided to stop. Both turn off reminders. Do not call keeps the pin and strips everything else after confirmation (proposed), so nobody returns by mistake.

### Studies and toolbox

| ID | Requirement | Done when |
| --- | --- | --- |
| S1 | Turn a return visit into a Bible study | The visit history carries over |
| S2 | Track the current lesson and progress | There is one layout, and unused fields stay out of the way |
| T1 | Record each item left or shown, plus what was covered from it | The next visit shows where the last one stopped |
| T2 | Add items by typing, or by sharing a link from JW Library. **Left out of 1.0.1 by the owner's decision:** sharing to or linking with JW Library | Items used before appear as suggestions |

### Time and planning

| ID | Requirement | Done when |
| --- | --- | --- |
| C1 | Remind the user one day before and one hour before a planned visit | Custom reminders can be added or removed |
| C2 | Show a calendar of planned visits and ministry days | Tapping a day shows its visits and hours |
| C3 | Offer Pioneer mode with regular, auxiliary and special campaign goals | It is off by default, and every hour goal can be edited |
| C4 | Show a small monthly summary under More | Hours and studies can be copied as text |
| C5 | Nudge the user to log the visit one hour after its planned time | The delay can be set to one or two hours, and no nudge comes if the visit is already logged, moved or cancelled |

[Wikipedia](<https://en.wikipedia.org/wiki/Pioneer_(Jehovah%27s_Witnesses)>) lists 600 hours a year for regular pioneers and 30 a month for auxiliary pioneers. Confirm these and the reduced campaign figure with pilot pioneers before setting them as defaults.

### Sharing and cover

| ID | Requirement | Done when |
| --- | --- | --- |
| H1 | Share a person through a link | The sender chooses which details go, ticks a box to confirm the person agreed, and needs no account |
| H2 | Hand over one person or several at once | They turn grey on the sender’s phone and stop sending reminders |
| H3 | Let the friend choose how long they cover | Options are a number of visits, a number of weeks, until I change it, or until the owner returns |
| H4 | Say in words who a covered person belongs to, such as “for Daniel” | The friend can change times and arrangements |
| H5 | Send new visits home with Hand back | Only new entries go, each marked with the friend’s name |
| H6 | Clear the friend’s copy when cover ends | It stays grey for 14 days, then deletes itself |
| H7 | Let the owner take a person back at any time | It works even if the friend never hands back |

### Backup and safety

| ID | Requirement | Done when |
| --- | --- | --- |
| B1 | Export everything to one file, saved wherever the user chooses | The file is locked with a passphrase, and the app warns that a lost passphrase cannot be recovered |
| B2 | Import a backup | The user chooses merge or replace, and a failed import changes nothing |
| B3 | Lock the app with a PIN or fingerprint | It is optional, under More |

## Privacy and platform rules

Keeping data on the phone lowers the risk but does not remove legal duties. The people being recorded are householders, who may not know a record exists. This section is not legal advice.

- **Kenya:** the [Data Protection Act](https://www.odpc.go.ke/wp-content/uploads/2024/02/TheDataProtectionAct__No24of2019.pdf) covers personal data, and its [definition of sensitive data](https://www.dlapiperdataprotection.com/?c=KE&t=law) includes belief and family details. Ask the data commissioner’s office whether running the share relay requires registration.
- **European Union:** in 2018 the top court held that [notes from door-to-door preaching](https://lawandreligionuk.com/2018/07/10/jehovahs-witnesses-and-data-collection-cjeu/) must follow data protection law. Get advice before promoting the app there.
- **What the app does about it:** few required fields, a required tick before sharing to confirm the householder agreed, quick permanent delete, and a privacy policy in plain words.
- **jw.org content:** the [terms of use](https://www.jw.org/en/terms-of-use/) bar putting its artwork, text, publications or trademarks in an app. Resow stores only typed titles and links the user shares in. It states clearly that it is unofficial.
- **Location:** pinning uses location only while the app is open. The nudge runs on the planned time, so the app never needs background location.
- **Donations:** Google’s [payments guidance](https://support.google.com/googleplay/android-developer/answer/10281818?hl=en) exempts tips only when all the money reaches the creator and the giver gets nothing digital in return. It also restricts links to outside payment pages. Keep the Buy Me a Coffee button on the website until Google’s position on an in-app link is confirmed.

## Build spec

### Screens

| Tab | What it shows | Main action |
| --- | --- | --- |
| Today | Who is due, who is overdue, anyone being covered | Log visit |
| Studies | One searchable list, in order of due date | Add study |
| Map | Pins with avatars, directions through the phone’s map app | Add location |
| Schedule | Calendar, planned visits, hours when Pioneer mode is on | Plan a visit |
| More | Monthly summary, backup, app lock, settings, about | None |

### Design direction

Resow should feel like a well-made Apple app: quiet, modern and minimal, with content first and decoration last.

- **Layout:** generous white space, large screen titles, grouped lists, few dividing lines.
- **Colour:** five themes to choose from (Green by default, Brown, Blue, Purple and Pink), each in light and dark. Within a theme, one accent sits on neutrals of the same hue. The app icon and website stay green. Overdue, covered and do not call are always written in words, never shown by colour alone.
- **Type:** four fonts to choose from: Modern (Inter, the default), Rounded, Classic and Easy to read. Apple licenses its own San Francisco font [for Apple platforms only](https://fontalternatives.com/blog/sf-pro-font-license-free-alternatives/), so it cannot ship on Android.
- **Icons:** one open-licensed outline set. Apple’s SF Symbols carry a similar limit.
- **Motion:** short and smooth, with a reduced-motion option.
- **Respect for the phone:** Android’s back gesture, text scaling and share sheet work as Android users expect.
- **Access:** large tap targets, visible focus, readable text in light and dark mode.

Use Apple’s own apps as a reference for spacing and calm, not as screens to copy. The seed idea now has a simple form: each person’s visits appear as seeds in a row, as a memory aid and never a score.

The [Resow design system](https://claude.ai/artifact/8GLf4KvaegEyNUUU1CoaFC) holds the colours, type, spacing and first components. Where it differs from this page, it wins.

### Data model

| Record | Key fields |
| --- | --- |
| Person | id, name, gender, contact, address, pin, location notes, avatar, first visit, best day and time, status |
| Visit | id, person, date, outcome (met or not home), discussed, next topic, author name |
| Planned visit | id, person, date and time, reminder offsets |
| Study | id, person, publication, lesson, progress note |
| Toolbox item | id, title, link, last used |
| Item used | visit, toolbox item, what was covered |
| Voice note | id, visit, file, length |
| Ministry day | date, minutes, type, campaign |
| Cover | id, person, role, end rule, status, clear-on date |

Every record has a random id and a last-changed time. That lets a hand back or an import merge without creating duplicates. Best time is a standing preference; reminders come from the planned visit.

### Cover and hand back

*Diagram: The relay only ever holds locked packages (cover and hand back · two phones, one relay)*

Owner's phone\
Relay server\
Friend's phone\
Picks details, locks them\
Holds locked package · deleted after pickup\
Opens link, sets cover\
Person is greyed out\
Makes and logs visits\
Taps Hand back\
Holds new visits only · deleted after pickup, too\
Adds visits to history

1. The sender’s app encrypts the chosen details with a new key and uploads the package.
2. The link carries the key after the `#`, the part a browser does not send to the server. The relay cannot read the package.
3. The friend’s app downloads only after they tap Accept, so a chat app’s link preview cannot use up the share.
4. The relay deletes the package once the app confirms it was saved, or after 7 days (proposed).
5. Hand back repeats the steps in reverse with new visits only.

Anyone holding an unused link can open it, so the sender can cancel a share until it is collected. A friend without the app sees a page that points to the store, then taps the link again after installing.

### Technology

| Part | Choice | Note |
| --- | --- | --- |
| App | Flutter | One codebase for Android and the web app |
| Storage | SQLite with encryption, through Drift | The key sits in the phone’s secure storage |
| Reminders | Local notifications | Rescheduled after a restart. Android 14 [denies exact alarms by default](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms) for most new apps, so test on real phones |
| Map | OpenStreetMap online, and a county at a time offline on Android | OpenStreetMap’s public tiles [do not allow offline use](https://operations.osmfoundation.org/policies/tiles/), so the county maps are our own files, made from the same data |
| Relay | Supabase, holding only locked packages, push addresses and times | Size limit, rate limit, and no logging of link contents |
| Links | Android App Links on resow.lensor.tech | Opens the app directly |

Turn off Android’s automatic cloud backup for the app. Otherwise records could be copied to the user’s Google account without them choosing it.

### Web app

The web app avoids Apple’s [US$99 yearly fee](https://studio.adalo.com/blog/apple-developer-program-guide), but it does less than an installed app. Google Play costs a single US$25.

| Limit | What Resow does |
| --- | --- |
| Websites cannot reliably schedule their own reminders. [Apple’s advice](https://developer.apple.com/forums/thread/735402) is to send them from a server | Offer opt-in web push. The server stores only a delivery address and a time. The person’s name is looked up on the phone, so it can appear in the reminder without reaching the server. A setting hides names |
| On iPhone, notifications [work only after Add to Home Screen](https://firt.dev/notes/pwa-ios/), on iOS 16.4 or later | Show a short install guide before the user adds anyone |
| Records kept in the browser can be cleared, and Safari does not share them with the installed app | Ask for persistent storage, guide the user to install first, and prompt for backups more often |
| A shared link opens Safari, not the installed app | Add “Paste a share link” inside the app |
| JW Library cannot share straight into it on iPhone | Let the user paste the link or type the title |
| Flutter [no longer creates offline support](https://docs.flutter.dev/platform-integration/web/faq) for web builds | Write a service worker, and test in airplane mode |

Drift [runs in the browser](https://drift.simonbinder.eu/web/), so both apps can share the same database code. A browser has no equivalent of the phone’s secure key storage, so the web app must not claim the same protection as Android.

### Marketing website

A small static site, built as ordinary web pages rather than in Flutter so it loads fast and appears in search.

- **Pages:** home, how it works, help, privacy policy, terms of use, notices, a page for people whose details were saved, and the landing page for shared links.
- **Main buttons:** Get it on Android, and Open the web app.
- **Donations:** the Buy Me a Coffee button lives here.
- **Quality bar:** meta tags and a preview image, no sideways scrolling, visible focus, and motion that stays smooth.
- **Honesty:** state that Resow is unofficial, and use only real screenshots and real testimonials.

### Web addresses

Resow uses subdomains of lensor.tech, so there is no new domain to buy.

| Address | Use |
| --- | --- |
| resow.lensor.tech | Marketing website and shared links |
| resow.lensor.tech/app/ | Web app |
| relay.resow.lensor.tech | Not needed at launch. A custom Supabase address is a paid extra, so use the standard one |

Treat the web app’s address as permanent. A browser ties saved records to the address, so moving later would leave users with an empty app until they import a backup. Keep lensor.tech renewed for the same reason.

### Search and discovery

The aim is to be found by publishers who search for a return visit app, first in Google Play, then on Google and in AI assistants. Thorough SEO here means useful pages and clean technical work, because Google penalises repeated keywords and mass-produced pages.

**What people type.** Google’s own suggestions on 25 December 2026 included “jw return visit app”, “jw ministry app”, “return visit app free”, “field service app for jehovah’s witnesses” and “jw pioneer hours”. They show real phrases but not how often each is searched.

| Page | Main phrase | What it must offer |
| --- | --- | --- |
| Home | return visit app for Jehovah’s Witnesses | What Resow does, real screenshots, download buttons |
| Return visits | how to keep track of return visits | A practical guide that helps even without the app |
| Cover a visit | share a return visit | How cover and hand back works, with a short video |
| Bible studies | Bible study tracker | Lessons, progress and what to cover next |
| Pioneer hours | jw pioneer hours | Current figures checked against jw.org, with a link |
| Privacy | private ministry app | What is stored, where, and what the relay can see |
| Help | how to back up, share, install on iPhone | One clear answer for each question |

Write “Jehovah’s Witnesses” in full in titles. “JW” may appear in natural sentences, such as “Is Resow an official JW app? No.” It never goes in the name, icon or web address.

**On every page**

- One clear title, one main heading, a unique description and a preview image
- The answer in the first two sentences, then the detail
- Plain web page text that loads without JavaScript
- Links between related pages, and descriptive text for each image
- An author name, a last-updated date and the unofficial notice

**Technical work**

- A sitemap, a canonical address for each page, and Search Console and Bing set up at launch
- App details marked up for search engines, with a price of 0. Google shows a star rating only from [real reviews](https://developers.google.com/search/docs/appearance/structured-data/software-app), so never invent one
- Fast loading on a low-cost phone with a slow connection
- Shared-link pages and the web app itself kept out of search results. Shared-link pages never show a name
- Links from lensor.tech to Resow, so search engines find it sooner

**AI assistants.** Google says [normal SEO is enough](https://developers.google.com/search/docs/appearance/ai-features) for its AI answers and that no special file is needed. ChatGPT finds sites through [its search crawler](https://developers.openai.com/api/docs/bots), so the site must allow it, along with the Claude and Perplexity search crawlers.

**Google Play listing.** Later, probably with version 2.0. Until then the website offers the Android app as a file. The listing matters most, since publishers can install from there directly.

| Field | Draft |
| --- | --- |
| Title, [30 characters at most](https://support.google.com/googleplay/android-developer/answer/9898842) | Resow: Return Visits & Studies |
| Short description, [80 at most](https://support.google.com/googleplay/android-developer/answer/13393723) | Private return visit and Bible study notes for Jehovah’s Witnesses, offline. |
| Full description | The problem, what Resow does, cover and hand back, privacy, then the unofficial notice |
| Screenshots | Log a visit, Today, Map, Cover a visit, Backup |

**The subdomain.** Google has said it [treats subdomains and folders the same](https://www.searchenginejournal.com/google-treats-subdomains-subdirectories-john-mueller-says/254687/), though some SEO specialists disagree. Either way, a new site starts with little standing, so expect search traffic to build over months.

**Measuring it.** Watch Search Console and Play Console for the phrases people used, clicks and installs. This needs no tracking inside the app. The first target is to rank first for “Resow app”, then to appear for “return visit app”.

### Build tools

MCP servers let an AI coding assistant use outside tools. Start with the first three and add the others only when they are needed.

| Tool | Job | Why this one | Cost to know about |
| --- | --- | --- | --- |
| [Dart and Flutter MCP](https://docs.flutter.dev/ai/mcp-server) | Finds code errors, runs tests, inspects the running app | Official, from the Dart team | None listed |
| [Figma MCP](https://developers.figma.com/docs/figma-mcp-server/remote-server-installation) | Reads the real design while coding | Official, and used in a published Flutter workflow | [About 20 calls a month](https://brightdata.com/blog/ai/best-mcp-servers-for-developers) on the free plan |
| Flutter's own [widget tests](https://docs.flutter.dev/testing/overview) | Open the screens, tap through them and check them | Part of Flutter. They are in `app/test/` and run with `flutter test` | None |
| [Context7](https://brightdata.com/blog/ai/best-mcp-servers-for-developers) | Supplies current package documentation | A regular pick in developer lists | 1,000 free calls a month |
| 21st.dev MCP | Supplies React components | Planned for the website, but not used in the end | Needs an API key. Check current limits |

Very Good Ventures, a Flutter consultancy, published a [workflow that joins Figma, Maestro and Dart](https://verygood.ventures/blog/pixel-perfect-flutter-designs-with-figma-and-maestro/). Resow does not use Maestro.

These picks rest on published recommendations, not side-by-side tests. One [designer’s review](https://griffinwooldridge.com/blog/mcp-servers-for-designers) says to install Mobbin first, but its author may earn a commission from it. Mobbin needs a paid plan, so the design phase uses free references and Resow’s own design system instead.

### Slash-command plugins

Plugins package ready-made skills, and often an MCP server, into one install. In Claude Code, type `/plugin` to browse them and `/` to see the commands they add.

| Plugin | What it is for | When to use it |
| --- | --- | --- |
| [Dart and Flutter](https://docs.flutter.dev/ai/agent-skills) | Official Flutter and Dart skills plus the Dart MCP server | Install first, for the whole app |
| [Figma](https://fastero.com/blog/best-claude-code-plugins) | Turns Figma files, components and design values into code | Once the screens exist in Figma |
| [Very Good AI Flutter](https://claudeskills.info/plugins/anthropics/claude-plugins-community/very-good-ai-flutter-plugin/) | A consultancy’s Flutter practices, with automatic code checks after edits | Optional. Compare it with the official plugin before keeping both |
| [Frontend Design](https://fastero.com/blog/best-claude-code-plugins) | Steers web pages away from the generic AI look | The marketing website, not the Flutter screens |

Frontend Design is the most-installed Claude Code plugin, with about 1.13 million installs in October 2026. Installs show popularity, not proven quality, so judge each plugin on one real screen. The install commands are in the README.

## Build order

1. **Design:** the five tabs and the visit screen in Figma, agreed before coding.
2. **Web check:** a small test on a real iPhone covering install, saved records, offline use and one notification. If it fails, rethink the iPhone plan early.
3. **Core:** people, visits, pins, storage and delete.
4. **Remember:** reminders, nudge, calendar, Today screen, not at home.
5. **Protect:** export, import and app lock. Testers should not enter real people before this works.
6. **First pilot:** publishers and pioneers on Android, with a check that nothing is lost on update.
7. **Depth:** studies, toolbox, voice notes, Pioneer mode, monthly summary.
8. **Sharing:** relay, cover and hand back, tested between two phones, including cancelled and expired links.
9. **Web app and website:** offline support, opt-in push, install guide, privacy policy.
10. **Public launch.** The Google Play part comes later, probably with version 2.0. A personal Google Play account created after 13 November 2023 needs a [closed test with 12 testers for 14 days](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) first. A second pilot can serve as that test.

## Risks

| Risk | Response |
| --- | --- |
| A Spanish-language technology company already trades as [Resow](https://resowsolutions.com/). No exact trademark turned up in the WIPO, US or Australian searches on 25 December 2026, apart from “Sud Resow” in France, for building work | Find out where that company operates and what it sells, and repeat the name check just before publishing |
| A lost phone means lost records | Prompt for a backup after the first five people, then monthly (proposed) |
| A shared link reaches the wrong person | One-time pickup, expiry and cancel |
| Reminders arrive late on some Android phones | Test on low-cost phones during the first pilot |
| Sharing delays the launch | Pilot everything else first, since the app is useful without it |
| An iPhone user loses records when browser data is cleared | Install guide first, frequent backup prompts, and a plain warning about the risk |
| Several established apps already compete for the same searches | Lead with cover and hand back, and ask pilot users for honest Play reviews after launch |

## Open questions

- [ ] Is resow.lensor.tech the long-term home for the web app, before anyone saves records there?
- [x] Is an opt-in reminder server acceptable for the web app, if it never stores names?
- [x] Which map provider? OpenStreetMap, see `docs/decisions/0007-map.md`.
- [x] Is offline map viewing needed? Yes, by county, on Android. See `docs/decisions/0007-map.md`.
- [ ] Are the hour goals right for regular, auxiliary and campaign months?
- [ ] Does JW Library’s share button send a title as well as a link? Test on a phone. (Left out of 1.0.1, see T2.)
- [ ] Does the share relay need registration in Kenya?
