# UI and UX design brief

Resow should feel like a well-made Apple app: quiet, modern and finished. A publisher should be able to use it one-handed, outdoors, while walking away from a door.

## Principles

1. **Remove first.** If a screen works without something, leave it out.
2. **One main action.** Each screen has a single filled button.
3. **People before data.** Names and next steps come first, numbers last.
4. **Words, not just colour.** Overdue, covered and do not call always carry a label.
5. **Private by feel.** No names on the app switcher when app lock is on.

## Colour

All shades share one green hue. These pairs were calculated to meet the 4.5:1 contrast level for text.

| Role | Light | Dark |
| --- | --- | --- |
| Background | #F6F8F6 | #101512 |
| Surface | #FFFFFF | #19201C |
| Main text | #18211C | #EDF2EE |
| Second text | #56635B | #A3B0A8 |
| Accent | #2F6B4A | #8CC7A5 |
| Text on accent | #FFFFFF | #101512 |
| Control border | #7F8C84 | #6F7D75 |

Destructive actions use the word Delete, an icon and a confirmation. A red outside the green family is allowed only there (proposed).

## Type

Use Inter, in regular, medium and semibold. Nothing thinner than regular.

| Style | Size and line height | Weight |
| --- | --- | --- |
| Large title | 32 / 38 | Semibold |
| Section title | 20 / 26 | Semibold |
| Body | 17 / 24 | Regular |
| Button | 17 / 22 | Semibold |
| Small text | 14 / 20 | Medium |

Everything must hold up at 200% text size. Button labels never wrap: use short words and let the button grow.

## Space, shape and motion

- **Spacing:** 4, 8, 12, 16, 24, 32 and 48. Screen edges use 20.
- **Corners:** 12 for controls, 20 for sheets and groups.
- **Touch size:** at least 48 by 48.
- **Lines:** group with space first. Use a divider only inside long lists.
- **Shadows:** almost none. Tint them with the background colour.
- **Motion:** 150 to 250 milliseconds, eased. Turn it off when the phone asks for reduced motion.
- **Gradients:** avoid them in the app. On the website, use eased gradients within the green hue.

## Main screens

| Screen | Order of content | Main action |
| --- | --- | --- |
| Today | Date, next visit, others due, overdue | Log visit |
| Person | Avatar and name, next step, last visit, history | Log visit |
| Log visit | Met or not, discussed, next topic, next visit | Save |
| People | Search, simple filters, list | Add person |
| Map | Map, pins, preview sheet | Pin this spot |
| Schedule | Month, chosen day, hours if Pioneer mode is on | Plan a visit |

Design each one empty, loading, full, with an error, and with very long names, in light and dark.

## Voice

Plain, warm and short. "Time to resow with Mary." "Nothing planned today." Never scold: say "Due last Tuesday", not "You missed a visit".

## Using Mobbin

Mobbin is for finding patterns, not copying screens. Its MCP needs a [paid plan](https://21st.dev/blog/mobbin-mcp-claude), and its library covers iPhone and web apps but [not Android](https://www.paralect.com/mcp/top-design-mcp-servers).

| Look for | To decide |
| --- | --- |
| Personal contact and relationship apps | Person page and history |
| Calm to-do and habit apps | Today screen, due and overdue |
| Quick journal entry | Log visit speed and optional fields |
| Map with a bottom sheet | Pin preview |
| Empty states and permission requests | First launch and reminders |
| Privacy-focused onboarding | Welcome screen |

For each screen, review five to eight examples. Write down three patterns to use and one to avoid, then design an original screen. Save the notes and links, not the screenshots, in `docs/design/research.md`.

## Using 21st.dev

[21st.dev](https://21st.dev/mcp.md) supplies React components. They run on the marketing website, but not in the Android app or the web app, because both are built in Flutter.

- **Website:** use them directly for navigation, feature sections, questions and the footer. Restyle each one with the colours, type and spacing above.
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
