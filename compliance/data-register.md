# Data register

What Resow handles, who can read it and when it goes. Update this before any change that moves data.

## On the user's device

| Data | Readable by us | Deleted |
| --- | --- | --- |
| People, visits, notes, pins, photos, voice notes, studies, hours | No | By the user |
| Covered copies of a friend's person | No | 14 days after cover ends |
| Exported backup | No, locked with the user's passphrase | By the user |
| Light or dark on the website, in the browser | No | By the user, with the site data |

The user decides what to record and why. These records include beliefs, home details and family details, which Kenyan law treats as sensitive.

## On our server

| Data | Purpose | Reason in law (to confirm) | Kept |
| --- | --- | --- | --- |
| Locked share package | Pass it to the chosen friend | The user's request, with the visited person's consent | Until collected or cancelled, at most 7 days |
| Scrambled link and management codes, status, dates | Make a link work once | The user's request | At most 7 days |
| Keyed hash of network address, hourly count | Stop abuse | Legitimate interest | About 1 day |
| Web push address and keys | Deliver web reminders | Consent | Until turned off, or 180 days unused |
| Random reminder reference and time | Deliver web reminders | Consent | Until sent, or 2 hours after due |
| Website feedback: kind, message and, if given, an email address | Improve Resow, answer people | Legitimate interest | Until dealt with, at most 12 months |
| Google Play waitlist: an email address and the date it was given | Tell people when Resow is in Google Play, invite them to test it there | Consent | Until that has been done, at most 12 months, or until they ask for removal |
| Emails sent to us | Answer people | Legitimate interest | 12 months after the last reply |

Cleaning up is done by the `purge_expired` job. Check that it runs, because every "kept" promise depends on it. Emptying the `waitlist` table once everyone has been told and invited, and removing an address when its owner asks, is done by hand in the Supabase dashboard.

## Providers

| Provider | Gets | Location | Agreement |
| --- | --- | --- | --- |
| Supabase | Everything in the server table except emails, plus technical logs | Database in Ireland (EU). It says [logs are stored in the EU](https://supabase.com/legal/privacy-resources/data-residency-and-transfers-faq) | [ ] Data processing terms accepted on ____ |
| OpenStreetMap Foundation | Network address, map area viewed | Its servers are in many countries, through a delivery network ([its policy](https://osmfoundation.org/wiki/Privacy_Policy)) | No contract with us. Its [tile rules](https://operations.osmfoundation.org/policies/tiles/) apply |
| GitHub | Network address, which county map is downloaded (Android, only when someone asks for one) | Outside Kenya | Its standard terms |
| Cloudflare | Network address, pages opened, address of shared links without the key | [ ] To confirm | [ ] |
| Google Play | A tester's email address, only after that person has agreed to test | Outside Kenya | Its standard terms |
| Google, Apple, Mozilla | Web push delivery | Outside Kenya | Their standard terms |
| Email provider | Emails sent to us | [ ] To confirm | [ ] |

## Open points

- [ ] **Backups at Supabase.** Deleted rows may stay in its backups for a while. Find out how long on the chosen plan, then add it to the privacy policy
- [ ] **Links in web logs.** The part after `#` never reaches a server, but `/s/<token>` can appear in the website host's logs. Turn logging off for that path, or keep it as short as the host allows
- [ ] **Supabase function logs.** Confirm that request bodies and tokens never appear
- [ ] **Region.** Kenyan guidance treats overseas cloud hosting as a [transfer abroad](https://www.insideprivacy.com/cross-border-transfers/kenya-issues-new-cross-border-data-transfer-guidance-familiar-concepts-but-important-local-differences/). Record why the chosen region is acceptable
