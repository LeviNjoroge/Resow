// Every page in the sitemap. `updated` is the day its words last changed: change it when you edit the page.
// Plain JavaScript, because the build, the checks and the preview images all read it.
export const pages = [
  {
    path: '/', key: 'home', kind: 'home', updated: '2026-12-27',
    title: "Resow: Return Visit App for Jehovah's Witnesses",
    description: 'Remember every return visit and Bible study without writing at the door. Resow keeps your notes private, works offline and lets a friend cover a visit.',
    h1: 'Remember the people you visit',
    preview: '/preview.png',
  },
  {
    path: '/install', key: 'install', kind: 'page', updated: '2026-12-27',
    title: 'Install Resow on Android, iPhone or a Computer',
    description: 'How to install Resow: from Google Play on Android, or as a web app on an iPhone, iPad or computer. Short steps for each, and what to know first.',
    h1: 'Install Resow',
    short: 'Install',
    preview: '/previews/install.png',
    previewText: 'Install Resow on Android, iPhone or a computer',
  },
  {
    path: '/feedback', key: 'feedback', kind: 'page', updated: '2026-12-27',
    title: 'Send Feedback or Report a Problem | Resow',
    description: 'Tell us what would make Resow more useful in the ministry, or what went wrong. Please leave out the people you visit.',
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
