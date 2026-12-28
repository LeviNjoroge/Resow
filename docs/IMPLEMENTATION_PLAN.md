# Implementation plan

Build the part people use every day first, and add the server only once the app is useful without it. Each phase ends with something you can hold and test. Do not start the next phase until the gate is passed.

## Phases

| Phase | Build | Gate |
| --- | --- | --- |
| 0. Setup | Repository, documents, tools, Flutter project, automatic checks | An empty app runs on your Android phone |
| 1. Design | Agree the eight screens in the design system, then build them in Flutter with sample people | You approve the simplified screens in light and dark and at 200% text, with all five colours working |
| 2. iPhone check | Tiny web app: install, save, reopen offline, one push message | It works on a real iPhone, or the web plan changes |
| 3. Core | Records, people, visits, pins, delete | Everything survives a restart and an update |
| 4. Remembering | Planned visits, reminders, nudge, calendar, Today | Reminders arrive on two different Android phones |
| 5. Protection | Export, import, app lock | A full export, reinstall and import loses nothing |
| **Pilot 1** | Publishers and pioneers use it with invented people first, then real ones | No lost records in two weeks |
| 6. Depth | Studies, toolbox, voice notes, Pioneer mode, summary | Pilot users confirm the hour goals |
| 7. Sharing | Supabase tables and functions, share, cover, hand back | All link tests pass between two phones |
| 8. Web app | Offline support, install guide, web reminders, paste a link | A week of use on a real iPhone |
| 9. Website | Static site with Astro, React components and SEO | The SEO checklist passes |
| 10. Release | Privacy policy, and the Android app as a file on the website. Later, probably with version 2.0: store listing, closed test | 12 testers for 14 days, if your Play account needs it |

Login is version 2. With no records in the cloud, an account adds little, so it is not part of this plan.

## What depends on what

```mermaid
flowchart LR
  P0["0 Setup"] --> P1["1 Design"] --> P3["3 Core"] --> P4["4 Remembering"] --> P5["5 Protection"] --> Pilot["Pilot 1"]
  P0 --> P2["2 iPhone check"] --> P8["8 Web app"]
  Pilot --> P6["6 Depth"] --> P10["10 Release"]
  Pilot --> P7["7 Sharing"] --> P10
  P7 --> P8 --> P10
  P1 --> P9["9 Website"] --> P10
```

## First tasks

- [x] Put the documents in `docs/` and commit them
- [ ] Install the tools and confirm each one connects
- [x] Create the Flutter project with the ID `tech.lensor.resow`
- [ ] Add formatting, analysis and tests to run on every push
- [x] Turn `design-system/project/tokens.json` into ten Flutter themes: five colours, each light and dark
- [ ] Build Today and Log visit from the design system first, and review them on a real phone

## What only you can do

| Needed | Before |
| --- | --- |
| A yes to the design system, or what to change | Phase 1 |
| A borrowed iPhone | Phase 2 |
| Pilot publishers and pioneers | Pilot 1 |
| A Supabase project for testing, and later one for real users | Phase 7 |
| DNS access for lensor.tech | Phase 7 |
| A Google Play developer account | Phase 10 |
| The letter to Kenya's data commissioner, sent now, because a reply or a 60-day period could delay sharing | Phase 0 |
| Legal review of the starred documents in `compliance/README.md` | Phase 7 with real people |
| A privacy email, and the map and website hosts. Use an EU server region | Phase 7 |

## Definition of done

A task is done when it works on a real phone, has tests, handles its error states, passes with large text and a screen reader, and logs no personal details. "It compiles" is not done.

## If time runs short

Cut in this order: web reminders, voice notes, custom emoji, Pioneer campaign goals. Never cut backup, permanent delete or migration tests.
