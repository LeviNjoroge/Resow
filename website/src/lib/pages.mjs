// Every page in the sitemap. `updated` is the day its words last changed: change it when you edit the page.
// Plain JavaScript, because the build, the checks and the preview images all read it.
export const pages = [
  {
    path: '/', key: 'home', kind: 'home', updated: '2026-12-27',
    title: "Resow: Return Visit App for Jehovah's Witnesses",
    description: 'Remember every return visit and Bible study without writing at the door. Resow keeps your notes private, works offline and lets a friend cover a visit.',
    h1: 'The return visit app that lets a friend cover for you',
    preview: '/preview.png',
  },
  {
    path: '/how-to-keep-track-of-return-visits', key: 'return-visits', kind: 'guide', updated: '2026-12-27',
    title: 'How to Keep Track of Return Visits | Resow',
    description: 'What to write down after a return visit, when to write it, and a weekly habit that stops people slipping away. Works on paper or in any app.',
    h1: 'How to keep track of return visits',
    short: 'Return visits',
    preview: '/previews/return-visits.png',
  },
  {
    path: '/share-a-return-visit', key: 'cover', kind: 'guide', updated: '2026-12-27',
    title: 'Share a Return Visit So a Friend Can Cover It | Resow',
    description: 'How to share a return visit with another publisher while you are away: what to ask first, what to pass on, and how Resow brings the new notes home.',
    h1: 'Share a return visit while you’re away',
    short: 'Cover a visit',
    preview: '/previews/share-a-return-visit.png',
  },
  {
    path: '/bible-study-tracker', key: 'studies', kind: 'guide', updated: '2026-12-27',
    title: "Bible Study Tracker for Jehovah's Witnesses | Resow",
    description: 'A simple way to track each Bible study: the lesson, where you stopped, the question left open and what to prepare. Plus how Resow is made to do it.',
    h1: 'A Bible study tracker that remembers where you stopped',
    short: 'Bible studies',
    preview: '/previews/bible-study-tracker.png',
  },
  {
    path: '/pioneer-hours', key: 'pioneer', kind: 'guide', updated: '2026-12-27',
    title: 'Pioneer Hours: How to Plan and Track Them | Resow',
    description: 'Plan pioneer hours so a slow month does not become a hard one. How to find the current goal, set a weekly pace, log time and catch up calmly.',
    h1: 'How to plan and track pioneer hours',
    short: 'Pioneer hours',
    preview: '/previews/pioneer-hours.png',
  },
  {
    path: '/private-ministry-app', key: 'private', kind: 'guide', updated: '2026-12-27',
    title: "A Private Ministry App for Jehovah's Witnesses | Resow",
    description: 'What Resow is made to store, where it stays, what our server can see when you share a visit, and what the iPhone web app cannot protect as well.',
    h1: 'A private ministry app, and what that means',
    short: 'What stays private',
    preview: '/previews/private-ministry-app.png',
  },
  {
    path: '/web-app', key: 'web-app', kind: 'guide', updated: '2026-12-27',
    title: 'Ministry Web App for iPhone, Android and Mac | Resow',
    description: 'How the Resow web app will work on an iPhone, Android phone or computer: how to install it, how it differs from the Android app, and what to back up.',
    h1: 'A ministry web app for iPhone and any browser',
    short: 'Web app',
    preview: '/previews/web-app.png',
  },
  {
    path: '/help', key: 'help', kind: 'guide', updated: '2026-12-27',
    title: 'Help: Back Up, Share and Install on iPhone | Resow',
    description: 'Short answers about Resow: adding it to an iPhone Home Screen, backing up, moving to a new phone, sharing a visit and opening a share link.',
    h1: 'Help with Resow',
    short: 'Help',
    preview: '/previews/help.png',
    previewText: 'How to back up, share and install Resow',
  },
  {
    path: '/feedback', key: 'feedback', kind: 'page', updated: '2026-12-27',
    title: 'Send Feedback or Report a Problem | Resow',
    description: 'Tell us what would make Resow more useful in the ministry, or what went wrong. What to write, what to leave out and what happens to your message.',
    h1: 'Tell us what would help',
    short: 'Feedback',
    preview: '/previews/feedback.png',
  },
  // The four legal pages take their words from ../legal. `hash` pairs the date with the exact file:
  // when a file changes, `npm run check` fails until the date and the hash are updated together.
  {
    path: '/privacy', key: 'privacy-policy', kind: 'legal', updated: '2026-12-27', file: 'privacy-policy.md', hash: '12179df86049bec2',
    title: 'Privacy Policy | Resow',
    description: 'The Resow privacy policy: what stays on your device, what reaches us and for how long, the companies involved, and your rights.',
    h1: 'Resow privacy policy', short: 'Privacy policy', preview: '/previews/privacy.png',
  },
  {
    path: '/terms', key: 'terms-of-use', kind: 'legal', updated: '2026-12-27', file: 'terms-of-use.md', hash: 'f6f80442ca6ab83c',
    title: 'Terms of Use | Resow',
    description: 'The terms for using Resow, in plain words: your records, the people you write about, sharing, backups, reminders and what we cannot promise.',
    h1: 'Resow terms of use', short: 'Terms of use', preview: '/previews/terms.png',
  },
  {
    path: '/notices', key: 'notices', kind: 'legal', updated: '2026-12-27', file: 'notices.md', hash: '00a868c035ee3735',
    title: 'Notices | Resow',
    description: 'Resow is unofficial. Trademarks, fonts, icons, map credits and open source software used in Resow, and how to report a problem.',
    h1: 'Notices', short: 'Notices', preview: '/previews/notices.png',
  },
  {
    path: '/your-details', key: 'your-details', kind: 'legal', updated: '2026-12-27', file: 'if-someone-saved-your-details.md', hash: 'bbac90b311c25356',
    title: 'If Someone Saved Your Details in Resow',
    description: 'Did one of Jehovah\'s Witnesses save notes about you in Resow? Where those notes are, what you can ask for, and who can help.',
    h1: 'If someone saved your details in Resow', short: 'If someone saved your details', preview: '/previews/your-details.png',
  },
];

export const byKey = Object.fromEntries(pages.map((p) => [p.key, p]));
