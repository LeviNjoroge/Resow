# App flow

A new user reaches a working app in two taps, and there is no login. The main loop is plan, visit, log, and return.

## Main loop

```mermaid
flowchart TD
  Open["Open Resow"] --> First{"First time?"}
  First -->|yes| Welcome["Welcome: private, no account"] --> Today
  First -->|no| Locked{"App lock on?"}
  Locked -->|yes| Unlock["PIN or fingerprint"] --> Today
  Locked -->|no| Today["Today"]
  Today --> Person["Person"]
  Today --> Log["Log visit"]
  Person --> Log
  Log --> Outcome{"Did you meet?"}
  Outcome -->|"not at home"| Saved["Saved on the phone"]
  Outcome -->|yes| Notes["Discussed, next topic, next visit"] --> Saved
  Saved --> Remind["Reminders set"] --> Today
```

## Screens

| Tab | Screens inside it |
| --- | --- |
| Today | Due, overdue, covered, Log visit |
| Studies | List, search, person, edit person, study |
| Map | Pins, person preview, pin this spot |
| Schedule | Calendar, day, plan a visit, ministry hours |
| More | Monthly summary, backup, app lock, reminders, Pioneer mode, appearance, help, about |

## Key flows

### First launch

1. One welcome screen says what Resow does and that records stay on the phone.
2. **Start** opens Today. **Import a backup** sits below it.
3. Today is empty and offers **Add study**.
4. No permission request appears here.

On iPhone, the web app shows how to add Resow to the Home Screen before anyone can be added.

### Add a person

1. Tap **Add study** and enter a name or nickname.
2. Optionally tap **Add location**. The map opens where the user is, with the pin in the middle. Tap **Add location** again to keep it, or move the map first. The location permission appears the first time, with the reason.
3. Save. Everything else is under **Add more details**.

If location is refused or too inaccurate, the user can move the map to the spot or type a landmark.

### Log a visit

1. Tap **Log visit** on Today, on the person, or on the nudge.
2. Choose **Met** or **Not at home**. Not at home asks first, then saves, with Undo.
3. For Met, add what was discussed, what to cover next and, if there is anything, what was **Left or shown**. Hold the microphone for a voice note.
4. Choose the next visit, or **Decide later**.
5. **Save** confirms with a short message.
6. Open the saved visit to change it. **Delete** is there too. It needs a long press, then a confirmation.

Closing the screen keeps a draft.

### Reminders and nudge

1. When the first visit is planned, the app explains reminders and asks for permission.
2. Reminders arrive one day and one hour before.
3. One hour after the planned time, a nudge asks to log the visit, unless it was logged, moved or cancelled.

If permission is refused, Today still shows what is due, with a quiet link to turn reminders on.

### Cover and hand back

```mermaid
sequenceDiagram
  participant O as Owner's phone
  participant S as Supabase
  participant F as Friend's phone
  O->>O: Choose person and fields, lock package
  O->>S: Upload locked package
  O->>F: Send link in any chat app
  F->>S: Tap Accept, reserve package
  S->>F: Locked package
  F->>F: Unlock and save
  F->>S: Confirm saved
  S->>S: Erase package
  F->>F: Log visits during cover
  F->>O: Hand back, using a new link the same way
  O->>O: Merge new visits, marked with friend's name
```

- Before a link is made, the sender must tick that the person agreed. The box starts empty every time. The words are in `compliance/in-app-wording.md`.
- The person turns grey only after the user confirms the link was sent. **Take back** is always available.
- The friend chooses a number of visits, a number of weeks, until I change it, or until the owner returns.
- When cover ends, the friend's copy stays grey for 14 days, then is deleted.
- If the friend has no app, the page points to the store, or to `/install` while Resow is not in Google Play, and says to tap the link again.
- On iPhone, the user copies the link and taps **Paste a share link** in the app.

### Appearance

1. More, then **Appearance**. Mode is System, Light or Dark. Colour is Green, Brown, Blue, Purple or Pink. Font is Modern, Rounded, Classic or Easy to read.
2. Each choice applies at once and stays on the phone. There is no Save button.

### Backup

1. More, then **Back up**. Choose a passphrase, with a clear warning that it cannot be recovered.
2. **Save file** opens the phone's own file screen. **Send to another app** opens the share sheet.
3. **Import** shows what is inside, then offers **Add to what is here** or **Replace everything**. Replacing asks for confirmation.

## When things go wrong

| Situation | What the user sees |
| --- | --- |
| No internet while sharing | "You're offline. Your choices are saved. Try again when you're connected." |
| Link expired or cancelled | "This link has expired or was cancelled. Ask for a new one." |
| Link already used | "This link has already been used. Ask for a new one." |
| Key missing from the link | "Part of this link is missing. Copy the whole link and try again." |
| Same person shared twice | A choice to update the existing person or keep both |
| Wrong backup passphrase | "That passphrase doesn't open this backup." Nothing changes |
| Phone storage full | The draft stays on screen, with a clear message |
| Too many tries | "Too many tries. Wait a while and try again." |

For privacy, the server gives the same answer for expired, cancelled, used and unknown links. The app may only say "used" when it collected that link itself.
