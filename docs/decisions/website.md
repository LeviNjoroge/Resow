# Website

**Decision, 27 December 2026:** Astro with React components, built to static HTML, with no JavaScript in the browser.

## Why

The site is words, pictures and one form. React in the browser would add a download and do nothing for the reader. Astro runs the same React components once, at build time. If a page ever needs something interactive, that one component can be sent to the browser and the rest stays as it is.

## Few pages, and installing first

**Decision, 27 December 2026, at the owner's request.** The site had 13 public pages and said too much. It now has 7: home, install, feedback and the four legal pages. This replaces the page list and the search table in the PRD.

- **The home page** says what Resow is, shows three pictures, adds a few more facts, answers four questions and ends with installing. It stays under 650 words.
- **Install** is in the header of every page, on the first screen and at the end of the home page.
- **"Install on iPhone" leads to the steps,** not straight to the web app. Notes saved in Safari before it is on the Home Screen would not move across.
- **No store badges.** Plain buttons in our own style need no licence and look like the rest of the site.
- **The guides and help are gone.** What people must know (how the web app differs, backups, deleting, a link that doesn't open) is on the home page, `/install` and `/s`. Old addresses redirect.
- **The cost:** fewer pages can appear in search. The home page still aims for "return visit app for Jehovah's Witnesses". A guide can come back if Search Console shows that people look for it.
- **No account deletion page.** Google Play asks for one only when an app has accounts. Deleting data is covered in `/privacy` and on the home page.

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
- **Feedback is an ordinary HTML form.** It posts to one Supabase function, which answers with a redirect to a fixed page. No script, cookie, CAPTCHA or form service.
  - "Thank you" is shown only when the message was saved. Everything refused as possible abuse gets one shared "wasn't sent" page that does not say why.
  - Each caller can send five an hour, and everyone together 200, because a caller may invent the address the limit is based on.
  - `/feedback` uses the referrer policy `strict-origin`, not `no-referrer`. Otherwise browsers send `Origin: null` and the function cannot tell our form from another site's.
- **The web app's manifest is not here.** It belongs to `app.resow.lensor.tech`. Here it would offer to install the brochure.
- **Pictures are design drawings** and say so, until real screenshots replace them.
