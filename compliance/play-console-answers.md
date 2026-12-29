# Google Play answers

Suggested answers for the Android app as designed. Check each one against the finished app, because Google holds you responsible for them.

## Data safety

Google [does not count](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) data that stays on the device, or data locked so that neither you nor anyone in between can read it. The web app's reminders are not part of the Android app, so leave them out. The same goes for the website's feedback and waitlist forms.

| Question | Suggested answer | Why |
| --- | --- | --- |
| Does the app collect or share user data? | Yes | See the two rows below |
| Device or other IDs | Collected. Optional. Purpose: fraud prevention, security and compliance | Sharing stores a scrambled network address for about a day. Google counts scrambled identifiers |
| Location | **Decide before the listing** | OpenStreetMap receives the area viewed, and GitHub which county map is downloaded. The phone's own position is never sent |
| Names, addresses, contacts, notes, photos, audio | Not collected | They stay on the device, or leave only in a locked package |
| Crash logs | Not collected | True only while no crash-reporting tool is added |
| Encrypted in transit? | Yes | All connections use HTTPS |
| Can users ask for deletion? | Yes | Server data deletes itself within 7 days |

The last answer relies on Google's rule that automatic deletion within 90 days counts.

## Testers

Add an address from the website's waitlist to a tester list only after that person has agreed to test. The privacy policy promises this. Remove it from the tester list too when they ask.

## App content

| Form | Suggested answer |
| --- | --- |
| Privacy policy | `https://resow.lensor.tech/privacy` |
| Ads | No |
| App access | All features work without signing in |
| Target age | 18 and over. The app is not made for children |
| Content rating | Answer the questionnaire honestly. Users do not interact publicly, but they can send details to a friend, so mention that if asked |
| Government, financial, health, news | None apply |
| Account deletion | Not needed, because the app has no accounts |
| Category | Productivity (proposed) |

## Permissions

| Permission | Shown to Google as |
| --- | --- |
| Precise and approximate location, while in use | Pin a place and show the user on the map |
| Microphone | Voice notes recorded while a button is held |
| Notifications | Reminders set by the user |
| Exact alarms, only if testing proves they are needed | Reminders at a chosen time. Google limits this permission, so try without it first |

Do **not** request background location, contacts, call logs, text messages or access to all photos. Use Android's photo picker, which needs no permission. After each release build, check the merged manifest, because a package can add permissions without telling you.

## Listing text

Include near the top: "Resow is independent and is not an official app of Jehovah's Witnesses."

Google shows your developer name and email publicly, and may show your legal name and more for some account types and countries. [Check what will appear](https://support.google.com/googleplay/android-developer/answer/13628312?hl=en) before you create the account.
