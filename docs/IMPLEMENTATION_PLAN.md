# Implementation plan

Build the part people use every day first, and add the server only once the app is useful without it. Each phase ends with something you can hold and test. Do not start the next phase until the gate is passed.

## Phases

| Phase | Build | Gate |
| --- | --- | --- |
| 0. Setup | Repository, documents, tools, Flutter project, automatic checks | An empty app runs on your Android phone |
| 1. Design | Mobbin research, two directions, then the six main screens in Figma | You approve one direction in light and dark |
| 2. iPhone check | Tiny web app: install, save, reopen offline, one push message | It works on a real iPhone, or the web plan changes |
| 3. Core | Records, people, visits, pins, delete | Everything survives a restart and an update |
| 4. Remembering | Planned visits, reminders, nudge, calendar, Today | Reminders arrive on two different Android phones |
| 5. Protection | Export, import, app lock | A full export, reinstall and import loses nothing |
| **Pilot 1** | Publishers and pioneers use it with invented people first, then real ones | No lost records in two weeks |
| 6. Depth | Studies, toolbox, voice notes, Pioneer mode, summary | Pilot users confirm the hour goals |
| 7a. Sharing | Supabase tables and functions, share, cover, hand back | All link tests pass between two phones |
| 7b. Login | Optional email code, pending shares, delete account | Every feature still works signed out |
| 8. Web app | Offline support, install guide, web reminders, paste a link | A week of use on a real iPhone |
| 9. Website | React site with 21st.dev components and SEO | The SEO checklist passes |
| 10. Release | Store listing, privacy policy, closed test | 12 testers for 14 days, if your Play account needs it |

Login comes after sharing on purpose. With no records in the cloud, an account adds little, so nothing else should wait for it.

## What depends on what

```mermaid
flowchart LR
  P0["0 Setup"] --> P1["1 Design"] --> P3["3 Core"] --> P4["4 Remembering"] --> P5["5 Protection"] --> Pilot["Pilot 1"]
  P0 --> P2["2 iPhone check"] --> P8["8 Web app"]
  Pilot --> P6["6 Depth"] --> P10["10 Release"]
  Pilot --> P7a["7a Sharing"] --> P7b["7b Login"] --> P10
  P7a --> P8 --> P10
  P1 --> P9["9 Website"] --> P10
```

## First tasks

- [ ] Put the documents in `docs/` and commit them
- [ ] Install the tools and confirm each one connects
- [ ] Create the Flutter project with the ID `tech.lensor.resow`
- [ ] Add formatting, analysis and tests to run on every push
- [ ] Do the Mobbin research for Today and Log visit
- [ ] Review two designs for those screens on a real phone

## What only you can do

| Needed | Before |
| --- | --- |
| A Mobbin paid plan, or agreement to skip Mobbin | Phase 1 |
| Your design system, if the website should follow it | Phase 1 |
| A borrowed iPhone | Phase 2 |
| Pilot publishers and pioneers | Pilot 1 |
| A Supabase project for testing, and later one for real users | Phase 7a |
| An email sending service | Phase 7b |
| DNS access for lensor.tech | Phase 7a |
| A Google Play developer account | Phase 10 |
| An answer from Kenya's data commissioner's office about registration | Phase 7a with real people |

## Definition of done

A task is done when it works on a real phone, has tests, handles its error states, passes with large text and a screen reader, and logs no personal details. "It compiles" is not done.

## If time runs short

Cut in this order: login, web reminders, voice notes, custom emoji, Pioneer campaign goals. Never cut backup, permanent delete or migration tests.
