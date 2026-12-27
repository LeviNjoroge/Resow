# Technical requirements (TRD)

Resow is a Flutter app whose records stay on the phone. Supabase is only a relay: it passes on locked packages and sends web reminders, and it never stores a readable record. The PRD decides what to build; this document decides how.

## Decisions

| Topic | Decision |
| --- | --- |
| App | Flutter, one codebase for Android and the web app |
| Records | Encrypted SQLite on the phone. No records in the cloud |
| Login | Optional. Everything works without it |
| Server | Supabase: Postgres, Edge Functions, Auth and Cron |
| Marketing website | React, statically generated, using 21st.dev components |
| Design research | Mobbin MCP for patterns, Figma for the agreed screens |

## How the parts fit

```mermaid
flowchart LR
  subgraph Phone["Phone or browser"]
    UI["Flutter screens"] --> Rules["Visit, cover and reminder rules"]
    Rules --> DB[("Local records")]
    Rules --> Lock["Encrypt and decrypt"]
  end
  Lock -->|"locked package"| Fn["Supabase Edge Functions"]
  Rules -->|"time and push address"| Fn
  Fn --> PG[("Supabase Postgres")]
  Cron["Cron, every minute"] --> Fn
  Fn -->|"web push"| UI
  Site["Marketing website"] -->|"opens shared link"| UI
```

## App structure

| Layer | Responsibility | Suggested package |
| --- | --- | --- |
| Screens | Widgets and theme | Flutter |
| State | Screen state and dependencies | Riverpod |
| Navigation | Tabs, shared links | go_router |
| Records | Tables, queries, migrations | Drift |
| Encryption | Shares and backups | cryptography |
| Key storage | Database key on Android | flutter_secure_storage |
| Reminders | Android notifications | flutter_local_notifications |
| Location | One-time position for a pin | geolocator |
| Server | Function calls and optional login | supabase_flutter |

Before adding any package, check on pub.dev that it is maintained, supports Android and web, and has a suitable licence. Record replacements in `docs/decisions/`.

Screens never call the database, encryption or Supabase directly. They go through a repository, so tests can use a fake one.

## Functional requirements

| ID | Requirement |
| --- | --- |
| TR1 | Every PRD feature except sharing, login and web push works in airplane mode |
| TR2 | A save finishes on the phone before the screen confirms it |
| TR3 | Database changes use numbered migrations, tested from every released version |
| TR4 | Every record has a random UUID and a last-changed time, so imports and hand backs merge without duplicates |
| TR5 | Planned visits store local date, local time and time zone |
| TR6 | Reminders are rebuilt after a restart, an update, an import or a time zone change |
| TR7 | Supabase being offline never blocks logging a visit |
| TR8 | The app requests each permission only when the user first needs it |

## Sharing

1. The phone builds a package of only the chosen fields. Voice notes are left out, and the avatar photo is shrunk or omitted.
2. It creates a random 256-bit key and encrypts the package with an established authenticated cipher, such as XChaCha20-Poly1305.
3. It creates a random link token and a private management token. Supabase receives only SHA-256 hashes of them, plus the locked package.
4. The link is `https://resow.lensor.tech/s/<token>#<key>`. Browsers do not send the part after `#` to a server.
5. The friend taps Accept. The app reserves the package for ten minutes, saves it, then confirms.
6. Confirming erases the package. Unused packages are erased after seven days.

The limit is about 1 MB per package. Hand back uses the same steps with new visits only.

## Optional login

Login adds two things at launch: seeing and cancelling your pending shares from another device, and managing web reminder devices. It does **not** back up records, and the app must say so on the login screen.

- Sign in with a one-time code sent by email. There is no password.
- An account stores the email address and links to pending shares and reminder devices.
- Signing out leaves every record on the phone.
- Google Play requires a way to [delete the account](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en) in the app and from a web page.
- Supabase's built-in email sender is [limited to two messages an hour and to your own team](https://supabase.com/docs/guides/auth/auth-smtp), so a separate email service is needed before testers can log in.

## Security

| Threat | Protection |
| --- | --- |
| Someone breaks into Supabase | Only locked packages, hashes, email addresses, push addresses and times are there |
| A shared link is forwarded | It works once, expires, and can be cancelled |
| A chat app previews the link | Previewing never collects the package |
| Someone guesses links | Tokens are random 256-bit values, and requests are rate limited |
| The phone is lost | Android encryption, optional app lock, and an exported backup |
| Secrets leak from the app | The app holds only the Supabase URL and publishable key |

Never log request bodies, links, tokens or full network addresses. The web app cannot protect its database key as well as Android can, so it must not claim to.

## Quality targets

| Measure | Target (proposed) |
| --- | --- |
| Cold start on a low-cost Android phone | Under 2.5 seconds |
| Saving a visit | Under 200 milliseconds |
| Smooth lists | 1,000 people and 10,000 visits |
| Web app first load | Measured in Phase 2, then a limit is set |
| Tests | Merging, reminders, encryption, import and migrations all covered |

## Environments and cost

Use a local Supabase for development, one project for testing and one for real users. Never put real householders in the first two.

The free plan [pauses a project after a week without activity](https://supabase.com/pricing), which would break shared links and reminders. It suits development. Plan for the Pro plan, from US$25 a month, before the public launch.

A custom address such as `relay.resow.lensor.tech` is a [paid extra](https://supabase.com/docs/guides/platform/custom-domains). Use the standard Supabase address instead.
