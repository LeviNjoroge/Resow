// Pages the site no longer has, and the nearest page that remains. scripts/hosting.mjs writes these for each kind of
// host, and scripts/check.mjs follows every one. Keep a line here for any address that is ever removed.
export const redirects = [
  ['/web-app', '/install'],
  ['/help', '/#questions'],
  ['/share-a-return-visit', '/#cover'],
  ['/how-to-keep-track-of-return-visits', '/#after'],
  ['/bible-study-tracker', '/#more'],
  ['/pioneer-hours', '/#more'],
  ['/private-ministry-app', '/#private'],
];
