# Website

**Decision, 27 December 2026:** Astro with React components, built to static HTML. Since 28 December 2026 there is one small script of our own (below), and since 29 December a video on the home page.

## Why

The site is words, pictures and one form. React in the browser would add a download and do nothing for the reader. Astro runs the same React components once, at build time. If a page ever needs something interactive, that one component can be sent to the browser and the rest stays as it is.

## One small script, and light first

**Decision, 28 December 2026, at the owner's request.** Visitors with Android phones come first, and the site should move, be light by default and offer dark. Some of that needs a script.

- **One file, `public/site.js`,** written by hand, with no library. It remembers dark mode, picks the visitor's kind of device for installing, and brings sections in on scroll. It sends nothing, and stores one word on the device, only for people who choose dark.
- **It loads before the page is drawn,** so that nobody who chose dark sees a flash of light. That costs one small request on the first visit. After that the browser keeps it.
- **The page is complete without it.** Nothing is hidden until the script is running and has something to bring it back.
- **Never on `/s`.** A shared link has its key after the `#`, where any script on the page could read it. Those pages have no script, and their security policy allows none.
- **Light for everybody,** whatever the device is set to. Dark is one tap away, and the pictures change with it.
- **One Install button.** It used to say "Install on iPhone", which left out most visitors. Now `/install` has a switch: Android, iPhone, Computer.
- **Three ways on Android:** the file, Google Play and the web app. What works today is first. While Resow isn't in Google Play there is a waitlist, a plain form like the feedback one. Google asks new developers for testers first, and the form says that people may be invited.
- **Motion** uses only movement and fading, which phones do smoothly. With reduced motion switched on, things only fade.

## Few pages, and installing first

**Decision, 27 December 2026, at the owner's request.** The site had 13 public pages and said too much. It now has 7: home, install, feedback and the four legal pages. This replaces the page list and the search table in the PRD.

- **The home page** says what Resow is, shows three pictures, lists a few more things it does, answers four questions and ends with installing. It stays under 280 words.
- **Install** is in the header of every page, on the first screen and at the end of the home page.
- **On an iPhone, Install leads to the steps,** not straight to the web app. Notes saved in Safari before it is on the Home Screen would not move across.
- **No store badges.** Plain buttons in our own style need no licence and look like the rest of the site.
- **The guides and help are gone.** What people must know (how the web app differs, backups, deleting, a link that doesn't open) is on the home page, `/install` and `/s`. Old addresses redirect.
- **The cost:** fewer pages can appear in search. The home page still aims for "return visit app for Jehovah's Witnesses". A guide can come back if Search Console shows that people look for it.
- **No account deletion page.** Google Play asks for one only when an app has accounts. Deleting data is covered in `/privacy`.

## The video

**Decision, 29 December 2026, at the owner's request.** The tutorial video is on the home page, after the three pictures, with a link to it on the first screen. It is the same wide film for every device.

- **On our own site,** not on YouTube, which would set cookies and tell Google who watches. The privacy pages promise neither happens.
- **Nothing is fetched until somebody plays it.** Then it is about 5 MB. It never starts by itself, and it has captions.
- **On a phone it opens on the whole screen,** because the page is too narrow to read it.
- **A few lines of code on the server,** `website/worker/films.js`, for the video only. An iPhone plays a video only when it can ask for a part of the file, and Cloudflare always sends files whole. Every other address is still a plain file. The code reads nothing about the visitor and keeps no log. Cloudflare's free plan allows 100,000 such requests a day.

## Not chosen

| Option | Reason |
| --- | --- |
| Next.js static export | Sends the React runtime to every visitor, even on a page of text |
| Vite with a hand-written build step | Works, but we would maintain what Astro already does: images, routes, styles |
| Tailwind or a component library | One stylesheet built from the design tokens is smaller, and there are few components |
| Analytics | The privacy pages promise none. Search Console gives search figures without it |

## Choices to know about

- **`/privacy` is the legal policy.** The app stores and the app link to it. The home page explains privacy in two short paragraphs.
- **Legal words come from `legal/`** at build time. The check compares every word.
- **Not released is the default.** One file switches on the store link, the web app link and the feedback form, each on its own day.
- **Feedback is an ordinary HTML form.** It posts to one Supabase function, which answers with a redirect to a fixed page. No cookie, CAPTCHA or form service, and it works without the script.
  - "Thank you" is shown only when the message was saved. Everything refused as possible abuse gets one shared "wasn't sent" page that does not say why.
  - Each caller can send five an hour, and everyone together 200, because a caller may invent the address the limit is based on.
  - `/feedback` and `/install`, which has the waitlist form, use the referrer policy `strict-origin`, not `no-referrer`. Otherwise browsers send `Origin: null` and the function cannot tell our form from another site's.
- **The web app's manifest is not here.** It belongs to the app, at `/app/`. Here it would offer to install the brochure.
- **The line under the first picture** says whether the pictures are screenshots or drawings.
