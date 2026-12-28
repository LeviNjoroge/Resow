# UI and UX design brief

Resow should feel like a well-made Apple app: quiet, modern and finished. A publisher should be able to use it one-handed, outdoors, while walking away from a door.

## Principles

1. **Remove first.** If a screen works without something, leave it out.
2. **One main action.** Each screen has a single filled button.
3. **People before data.** Names and next steps come first, numbers last.
4. **Words, not just colour.** Overdue, covered and do not call are always written out, once.
5. **Private by feel.** No names on the app switcher when app lock is on.

## Design system

The colours, type, spacing, corners, components and writing rules live in one place:

- **To look at:** [Resow design system](https://claude.ai/artifact/8GLf4KvaegEyNUUU1CoaFC)
- **To build from:** `design-system/project/README.md` for the rules and `design-system/project/tokens.json` for the values

Copy values from `tokens.json`, never from a picture. If this brief and the design system disagree, the design system wins.

**Five colour themes.** Green is the default. People can switch to Brown, Blue, Purple or Pink, each in light and dark. Screens use the plain colour names, so a theme never changes a layout.

**Four fonts.** Modern is the default. People can switch to Rounded, Classic or Easy to read. Layouts stay the same in all four.

**The logo** is in `brand/`. The app icon, store listing and website stay green, whatever theme someone picks.

**Its one signature is the seed row**, on a person's page only. Seeds are filled when you met, empty when nobody was home, and a leaf for a Bible study. It is a memory aid, never a score.

## Main screens

| Screen | Order of content | Main action |
| --- | --- | --- |
| Today | Next visit, then others due | Log visit |
| Person | Name and how to find them, next step, last three visits | Log visit |
| Log visit | Met or not, discussed, next topic, next visit, optionally what was left or shown | Save |
| Studies | One list in order of due date | Add study |
| Map | Map, pins, preview sheet | Add location |
| Schedule | Month, chosen day, hours if Pioneer mode is on | Plan a visit |

All six, plus More and Appearance, are drawn in the design system under `components/`, each with a short guide. Build from those. Check each one empty, loading, full, with an error, and with very long names, in light and dark. Check the Today screen in all five colours.

## Voice

Plain, warm and short. "Time to resow with Mary." "Nothing planned today." Never scold: say "Due last Tuesday", not "You missed a visit".

## Finding references for free

Mobbin's MCP needs a paid plan, so it is not used. These cover the same need:

| Source | Use it for |
| --- | --- |
| Google Play and App Store screenshots | How real apps lay out their main screens |
| Your own phone | Spacing, motion and how things feel in the hand |
| [Apple's design guidance](https://developer.apple.com/design/human-interface-guidelines) | Calm, spacing and hierarchy |
| [Android's design guidance](https://developer.android.com/design/ui/mobile) | Back gesture, notifications and permission requests |
| [Dribbble](https://dribbble.com) and [Behance](https://www.behance.net) | Mood only, because many shots were never built |

Look at contact apps for a person's page, calm to-do apps for Today, journals for Log visit, and maps for the pin preview. For each screen, note three patterns to use and one to avoid in `docs/design/research.md`, then design something original.

## Using 21st.dev

The website was built without it in the end: see `docs/decisions/website.md`. These rules hold if it is ever used.

[21st.dev](https://21st.dev/mcp.md) supplies React components. They run on the marketing website, but not in the Android app or the web app, because both are built in Flutter.

- **Website:** use them directly for navigation, feature sections, questions and the footer. Restyle each one with the design system's values.
- **App and web app:** use them as a reference for layout, states and motion, then build the widget in Flutter.
- Choose components with simple code. Check the licence, keyboard use and focus ring of each one.
- Skip animated backgrounds, glowing borders and anything that competes with the content.

## Done when

- [ ] A tester logs a visit one-handed in under 30 seconds without help
- [ ] Every status is clear in greyscale
- [ ] Screen reader order makes sense on the six main screens
- [ ] Text at 200% cuts nothing off
- [ ] No screen has two filled buttons
- [ ] Two people who have not seen the app can say what Today is for
