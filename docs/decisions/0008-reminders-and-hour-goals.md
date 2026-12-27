# Reminders and hour goals

**Decided, 27 December 2026.** Not yet tried on a real phone or a real iPhone.

## How reminders are kept right

`lib/core/reminders/reminders.dart` is the only place that schedules. It works out every reminder there should be, compares that with what is scheduled, and changes only the difference. It does so when a plan, a person or a choice changes, when the app opens and when it comes back.

- One day and one hour before a visit, unless the reader chose others. "Did you visit Mary?" comes one or two hours after, if it was not logged, moved or cancelled.
- A visit is a time on the wall. 2:00 pm stays 2:00 pm in another time zone, and "1 day before" is the same time the day before, also when the clocks change that night.
- Nobody handed over, deleted or marked Do not call is ever in the list.
- 200 at most, soonest first. Some phones allow an app 500 alarms.

## On Android: `flutter_local_notifications`

BSD licence, version 23.2.0, maintained. `flutter_timezone` (Apache 2.0) and `timezone` (BSD) were in the app already. Nothing goes through a server.

**No exact alarms.** A reminder an hour before a visit may be some minutes late. In return the app needs no special permission: Android 14 no longer gives the exact one by itself, and Google Play expects a clock or a calendar behind it. When the phone sleeps, Android decides the moment.

Permissions: the notification question (`POST_NOTIFICATIONS`), and `RECEIVE_BOOT_COMPLETED`, so that reminders survive a restart. After a restart they come back as they were. If the time zone changed too, they are put right when Resow is next opened.

**Words outside the encrypted records.** The plugin keeps the text of waiting reminders, a first name and a time, in the app's private storage, so that Android can show them while Resow is closed. That file is not encrypted by us. No address, note or full name is ever in it. **Names in reminders** therefore starts as hidden, so nothing about a person leaves the encrypted records until the reader chooses to show names. The drawing shows it on; it can start on once the privacy policy says this. Hiding them again takes the names out at once.

## In the web app: push messages

A browser cannot wake itself, so our server does it.

1. The browser gives an address for messages. `register-push` keeps it with a hash of a token that only this browser has.
2. `sync-reminders` keeps a list of times, each with a random ref.
3. Every minute `send-reminders` sends what is due. The message holds the ref and nothing else.
4. `web/sw.js` finds the words for that ref in this browser and shows them. If there are none, for example because the visit was cancelled without internet, it says "Open Resow to see your visits.", since browsers insist that something is shown.

The words are in the browser's own storage (IndexedDB), which is **not encrypted**. They go when reminders are turned off.

`web-push` 4.0.0 (Mozilla Public License 2.0, maintained by people at Mozilla) locks and signs the messages. Nothing about that is our own work. `supabase/tests/push_message.test.ts` opens a message without the library, following RFC 8291 and RFC 8292.

The server only calls the push services of Chrome, Edge, Samsung Internet, Firefox and Safari. Otherwise a stranger could make it call any address.

### Turning it on

The server part runs in the live project since 27 December 2026. The database makes its own keys and keeps them in Vault (`20261227210000_server_keys.sql`), so nobody copies or sees them. `send-reminders` made the pair for push messages on its first run. The public one is in `app/tool/cloudflare_build.sh`. **Never remove or replace that pair:** it would turn reminders off for everyone.

Tested live with an invented browser: registering, a reminder one minute ahead, the schedule, the call to Google's push service, and forgetting the browser when Google said it does not exist. Not tested: a real browser showing the notification.

An iPhone allows this only after Resow was added to the Home Screen.

## Hour goals

Every goal can be changed or left empty. The app never calls one official.

| | Suggested | Found on 27 December 2026 |
|---|---|---|
| Regular | 50 a month | jw.org, [Style and Terminology Guide](https://www.jw.org/en/global-communications/terminology-guide/): 600 hours a year, 50 a month |
| Auxiliary | Nothing | Same page: 15 or 30 hours a month |
| Special campaign | Nothing | No figure found |

The Regular and Auxiliary figures were read on that page on 27 December 2026. An older page, [on pioneers](https://www.jw.org/en/library/brochures/jehovahs-will/jw-pioneer/), gives earlier figures.
