# Sharing

**Decision, 27 December 2026:** A person travels as one package, locked on the sender's device with a random key that exists only in the link. The server passes the package on once and cannot open it.

## The link

`https://resow.lensor.tech/s/<token>#<key>`, each 32 random bytes as 43 characters.

- Browsers never send what follows `#`, and nor does the app. The app never writes the link to its records, its log or an address. The web page takes it out of the address and the history before the app starts.
- The server gets the SHA-256 of the token, of the word that cancels the link, and of a word made for each attempt to collect it.
- Closing "Your link is ready" forgets the key, so the link cannot be shown again.

## The package

One version byte (1), a 24-byte random nonce, the content locked with XChaCha20-Poly1305, and its 16-byte tag, written as base64. `resow-share/1/<kind>` is authenticated with it, so a hand over cannot be passed off as a share.

The content is a 4-byte length, that much JSON, then zeros. It is padded to 4 KiB or the next power of two up to 1 MiB, because the size would say how much is written about someone. More than that does not fit the server, and the app says to leave out some notes or people.

The app uses the same `cryptography` package as the backup, see 0009. `http` 1.7 (BSD 3), `share_plus` 13 and `app_links` 7 (Apache 2.0) do the rest. `supabase_flutter` was left out: it brings logins and stored sessions for four small calls.

What arrives is checked before anything is saved: ids, sizes, days, places, counts. Anyone can make a link.

## What goes along

| | Share | Hand over | Hand back |
| --- | --- | --- | --- |
| Name, emoji, place, pin | Yes | Yes | Name only |
| Phone, next visit | If chosen, on by default | Yes | No |
| Notes from visits | If chosen, off by default | Yes | Only visits made during the cover |
| Bible study | No | Yes | No |
| Email, male or female, best time, photo, voice notes | No | No | No |

## On the server

Four functions, `create-share`, `claim-share`, `confirm-share` and `cancel-share`, in front of the tables in `docs/BACKEND_SCHEMA.md`.

- Expired, cancelled, used, reserved and unknown links get the same answer, byte for byte.
- A caller's address is scrambled with a secret key before it is counted. Limits each hour: 30 new links and 60 of each other call for one caller, 500 and 2,000 for everyone.
- Bodies are cut off at their limit. Logs hold fixed sentences only.
- The package is erased only once the other device has saved it. If that message is lost, the app sends it again the next day it opens.

## On the phones

- Nothing changes for the sender until they answer "Yes, sent". Closing the page asks too.
- The box "agreed" starts empty, and empties again when what is shared, or who, changes. The answer is never saved. Other choices are, when the link could not be made.
- A cover ends after its visits or weeks, when Resow is opened or the day changes. The copy then stays grey for 14 days and is deleted. Keep visiting starts it again.
- Someone marked Do not call is never changed by a link. The app does not say who asked.
- Kept twice, a friend's person gets a new id, and the first one is remembered so that a hand back still finds its way.
- A phone knows which links it made or collected, by hash, for 8 days. Only then does it say "already used" or "you made this link".

## Differences from the drawings

- The drawings show "With Daniel until 14 January" to the owner. The owner's phone cannot know that day, because the friend chooses it later and nothing travels back. It says "With Daniel".
- A screen, "Someone shared a person with you", comes before "Daniel wants to share". The name is inside the package, and opening the package reserves it, so that waits for a tap.
- Added: Copy link, Your name, Friend's name, Change the number and Keep visiting.

## Before it can be switched on

- Done on 27 December 2026: the Supabase project (Ireland), its tables, the four functions and the secret. A person was shared between two browsers through it.
- Every build that should share needs these settings. Neither value is secret. Without them the sharing screens say it is not switched on.

  ```bash
  --dart-define=SUPABASE_URL=https://rnhnawucpnsrezxbwqzz.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_qheUT7G97S43l1jIslcX8Q_ImRHFQwK
  ```
- For links to open the Android app: `/.well-known/assetlinks.json` on resow.lensor.tech, with the SHA-256 of Google Play's signing key.
- A page at `/s/` on the website, for phones without Resow. It must not load anything from elsewhere or keep the address.
