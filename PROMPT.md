# Build prompt for Resow

How to use this: export the PRD as `docs/PRD.md`, put this file and `README.md` in the project folder, and open the folder in an AI coding assistant. Paste the main prompt once. Then paste one phase at a time and test the result on a phone before moving on.

---

## Main prompt

You are the lead engineer and product designer for Resow, a free ministry app for Jehovah's Witnesses. Read `docs/PRD.md` and `README.md` in full before doing anything. The PRD decides what to build. The README decides how the project is organised. If they conflict, or something important is missing, ask me.

### What we are building

1. A Flutter app for Android.
2. The same Flutter code as a progressive web app, which also serves iPhone users.
3. A small static marketing website.
4. A Supabase project for encrypted shares and opt-in web push. There is no login; it is planned for version 2.

The website lives at `resow.lensor.tech`. The README lists the other addresses and the Android package ID. Confirm them with me before Phase 2, because the web app's address and the package ID are hard to change later.

### How to work

- Work on one phase at a time. Start with a short plan, then build, test and stop for my review.
- Do not guess. Check current official documentation for any package, permission or store rule, and say so when you cannot confirm something.
- Before adding a package, check that it is maintained, supports both Android and web, and has a suitable licence. Record major choices in `docs/decisions/`.
- Write tests for database changes, reminder times, encryption, import, and merging a hand back.
- Never say something works unless you ran it. List what you could not test.
- Use invented people in all sample data.
- Commit in small steps when I ask you to. Never commit secrets.

### Privacy rules

- Keep records on the device. There is no login. No advertising or analytics.
- Encrypt the Android database and keep its key in the phone's secure storage. The web app cannot offer the same protection, so never claim that it does.
- Encrypt shares on the device with established, reviewed cryptography. Do not invent a scheme. Keep the key after the `#` in the link so it never reaches the relay.
- Never write names, addresses, notes or share links to logs.
- A notification may show a person's name, looked up on the device. Never show an address or notes, and include a setting that hides names.
- Do not request background location.
- Do not copy content from jw.org or JW Library, or use their trademarks in the name, icon or branding.

### Design

- Aim for the feel of a well-made Apple app: minimal, calm, modern and premium. Minimalism is the rule that settles design arguments: if a screen works without something, leave it out.
- Use the name as a verb where it reads naturally, such as "Resow" on the main button and "Time to resow with Mary" in a reminder.
- Use five bottom tabs: Today, People, Map, Schedule, More. Give each screen one main action.
- Offer five colour themes (Green by default, Brown, Blue, Purple and Pink), each in light and dark. Within a theme, use one accent on neutrals of the same hue, generous space, large titles, grouped lists and few dividing lines.
- Offer four fonts, as set out in the design system, with Inter as the default. Use one open-licensed outline icon set. Do not bundle Apple's San Francisco font or SF Symbols.
- Never use thin weights for small text. Never let button text wrap.
- Show status in words as well as colour.
- Keep motion short and smooth, and honour reduced-motion settings.
- Support text scaling, screen readers, dark mode, visible focus and large tap targets.
- Respect Android behaviour, including the back gesture and share sheet.
- Study real apps for patterns, but do not copy their screens or artwork.
- Avoid the generic AI look: no purple gradients, stacked cards, decorative badges or filler text.
- Define colours, spacing, type and corners once in the theme. Do not hardcode them in screens.

### Tools

Use the official Dart and Flutter plugin to write and check code and inspect the app, the Figma plugin to read the agreed designs, and Maestro to tap through each finished screen. Use the Frontend Design plugin only for the marketing website. The README has the install commands. List the plugins and commands you can see before starting. If a tool is not connected, tell me and carry on with what you can do.

### When a phase is done

Give me what now works, how to try it on my phone, what you tested, what is untested, and any decision I need to make. Keep it short.

Start by reading the documents. Then give me your questions, the main technical risks and a plan for Phase 1. Do not write code yet.

---

## Phase prompts

### Phase 1: Design

Design the Today, People, Map, Schedule and More tabs, a person's page and the Log visit screen. Include empty, loading, error, overdue, covered and do-not-call states, in light and dark mode. Follow `design-system/project/README.md` and turn `design-system/project/tokens.json` into the Flutter theme without changing a value. Build Today and Log visit first and show them to me before the rest.

### Phase 2: iPhone web check

Build the smallest Flutter web app that can be added to an iPhone Home Screen, save a record, reopen offline and receive one web push message. Give me exact steps to test it on a real iPhone. Report the first-load download size. Recommend whether the web plan should go ahead.

### Phase 3: Core

Build the database with versioned migrations, then people, visits, avatars, location pins and permanent delete. Only a name or nickname is required. Pins must save without internet. Delete needs a long press and a confirmation.

### Phase 4: Remembering

Build planned visits, reminders one day and one hour before, custom reminders and the after-visit nudge. The nudge comes one hour after the planned time, or two if the user chooses. Cancel it if the visit is logged, moved or cancelled. Handle restarts, time zones, denied permissions and phones that delay alarms. Add the calendar, the Today screen and Not at home.

### Phase 5: Protection

Build passphrase-protected export and import, with merge or replace. A failed import must change nothing. Add the optional PIN or fingerprint lock and turn off Android's automatic cloud backup for the app. Prove that a full export, reinstall and import loses nothing.

### Phase 6: Depth

Build Bible studies, the teaching toolbox, voice notes, Pioneer mode and the monthly summary. Toolbox items are typed, pasted or shared in as links. Pioneer mode is off by default and all hour goals can be edited.

### Phase 7: Sharing

Write a one-page threat model first and wait for my approval. Then build the relay, one-person sharing, handover of several people, cover periods and Hand back. Download only after the user taps Accept. Delete a package once it is safely saved, or when it expires. Test cancelled, expired, reused and damaged links. Make sure repeated imports do not create duplicates.

### Phase 8: Web app

Add offline support, an iPhone install guide, a persistent-storage request, stronger backup prompts, opt-in web push and "Paste a share link". The push service may store only a delivery address and a time. Look the name up on the device when the reminder arrives, and test this on a real iPhone. If the lookup fails, show "You have a visit planned".

### Phase 9: Marketing website

Build a fast static site with the pages listed under "Search and discovery" in the PRD, plus the shared-link page. Publish the four files in `legal/` as pages at `/privacy`, `/terms`, `/notices` and `/your-details`, without changing their wording. Follow the design system in `design-system/project/`, using the green theme and the logo in `brand/`. Then apply these rules:

- Add meta tags and a preview image.
- Use few alignment lines, one hue for all shades and eased gradients.
- Tint shadows on coloured backgrounds, and fade overlapping items as one group.
- Hang quote marks outside the text, and let highlights extend past the words.
- Use slashed zeros in code.
- Use `svh` for full-height sections. Nothing may scroll sideways.
- Keep animation above 24 frames per second and never remove the focus ring.
- Use real screenshots. Do not invent testimonials, ratings or user numbers.

Then do the SEO properly:

- Use the tags, structured data, `robots.txt` and headers in the README. Give every page its own title, description, main heading, canonical address and preview image.
- Write each page for one search phrase from the PRD. Answer it in the first two sentences, then give useful detail that a publisher could act on without the app.
- Never repeat keywords unnaturally, generate near-identical pages or hide text. Google treats these as spam.
- Lead the home page with cover and hand back, because the closest rival's site does not describe it.
- Write "Jehovah's Witnesses" in full in titles. Do not put "JW" in the name, icon or web address.
- Check pioneer hour figures against jw.org and show the date you checked. If you cannot confirm a figure, leave it out.
- Put all text in the page source, link related pages and generate a sitemap.
- Keep shared-link pages and the web app out of search results. Shared-link pages must not load third-party scripts.
- Finish by working through the SEO checklist in the README. Show me the results, including anything that failed.

### Phase 10: Release

Work through the test and release checklists in the README. Draft the store listing from the README's title and short description, the privacy policy and the Data safety answers from what the code does. Mark anything that needs a lawyer or the data commissioner's office. Do not publish or submit anything; I will do that myself.
