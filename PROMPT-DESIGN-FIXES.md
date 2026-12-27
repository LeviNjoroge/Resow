# Prompt: simplify the design

Paste this into your coding assistant after replacing the `design-system/` folder with the new one.

---

You built the first Resow screens faithfully, but the design itself was too busy. It has been redrawn. Your job is to bring every screen in line with the new version, and to **remove** far more than you add.

Read these first:

1. `design-system/project/README.md`: the five rules and the limits for each screen
2. `design-system/project/tokens.json`: new colours and text sizes. Several values changed, so rebuild the theme
3. The `preview.html` and `README.md` of each screen in `design-system/project/components/`

Where an older document disagrees with these, the design system wins.

## What was wrong

**It said things twice.** An "Overdue" label sat beside "Due last Tuesday". "Covering" sat beside "for Daniel". Every past visit had a filled dot and the word "Met". Today showed the date, which the phone already shows.

**Everything was bold.** Names, headings, labels, buttons and statuses were all semibold, so nothing stood out.

**Everything had a box.** Log visit had two boxed choices, two boxed fields and three wide buttons stacked together. More had three cards, seven icons and seven arrows.

**Text was cramped.** Small grey lines were pressed against large headings, such as "Next visit, 2:00 pm" on top of "Mary Wanjiru".

**The next step had to compete.** On Today, a tinted card, a row of dots, a wide button, two pictures and two labels all asked for attention at once.

**Colour was spread too widely.** Tinted backgrounds made the brown and pink themes look heavy. On the map, a green leaf on a dark green pin was hard to see.

**Some screens had no way out.** Log visit had no close button, and Appearance had no back button. Log visit also offered Delete before anything had been saved.

**Large text broke the app.** At 200%:

- "Achieng" split into "Achien" and "g"
- tab names ran together, and "More" went off the screen
- times printed on top of names in Schedule
- values printed on top of labels in More
- a note was cut off after "She asked about her"
- emoji spilled out of their circles
- calendar numbers touched

## Rules for every screen

- One large title. One filled button at most. One `title` line at most.
- Semibold only for titles, buttons and the chosen option. Names in lists are regular.
- A list row is a name and one line. State goes in that line, in words.
- No cards, tinted panels, status labels, dividing lines, section icons or arrows.
- Group with space: 32 between groups, and 48 around the most important thing.
- Never place two grey lines together, or a grey line above a large title.

## Screen by screen

| Screen | Remove | Keep, in this order |
| --- | --- | --- |
| Today | Date, card, seeds, "Also due", pictures, labels, lines | Title. Next person, time, topic, **Log visit**. Then the others as plain rows |
| People | Search box, filters, four headings, circles, labels, lines, floating button | Title with search and plus. One list in order of due date. "1 with a friend" |
| Person | Card, three tiles, dot beside each visit, the word "Met", tab bar | Back and three dots. Emoji, name, how to find them. Next visit, topic, **Log visit**. Call, Message, Directions as words. Seeds, last three visits, "All 4 visits" |
| Log visit | "Log visit" title, boxes, second microphone, Delete | Close and microphone. Name. Met or Not at home as one switch. Two notes on lines. Next visit as a row. **Save** |
| Map | Filled pin, pin tails, parks, floating button, drag handle, second button | Pale map. Emoji in white circles, the chosen one ringed. Locate and plus. A name, a time and Directions |
| Schedule | "Today" heading, label, floating button | Month with arrows and plus. One-letter weekdays. Chosen day in a circle. Its list |
| More | Group headings, cards, icons, arrows, Copy | Words on the left, values on the right, in three groups |
| Appearance | "More" line, "Mode" and "Colour" headings, names under each colour | Back. Title. One switch. The chosen colour's name, then five circles. Four fonts, each written in itself, with a tick on the chosen one |
| Menu | Icons | Four choices, each with one line |
| Empty screens | Dashed circles, centred text | One heading, one sentence, a button only if it helps |

**Delete** moves to editing: when someone opens a saved visit, show "Hold to delete" as red words under Save. It still needs a long press and a confirmation.

## Fonts

The type should feel rich and calm, close to Apple's own. Most of that comes from using the large-size drawing of the font in titles, which the first version did not do.

- Offer four fonts: Modern (Inter, the default), Rounded (Nunito), Classic (Source Serif 4) and Easy to read (Atkinson Hyperlegible Next). The weights and letter spacing for each are in the design system README.
- Get the full variable font files from each project or Google Fonts, not the web files in this folder, which cover fewer languages. Bundle them, so they work offline. Include each licence in the app's licence list.
- Set the optical size yourself with `fontVariations`, for example `FontVariation('opsz', 32)` and `FontVariation('wght', 700)` for a large title in Inter. Do not assume that Flutter does it for you. Compare a title at 14 and at 32 to confirm that it changes.
- Put the choice in one place in the theme. No widget should name a font.
- Report how much the four fonts add to the download size.
- The web app draws its own text, so it uses these bundled fonts on iPhone too.
- Never bundle Apple's San Francisco font.

## Large text

Build with the reader's text scale from the start. Do not cap the whole app or switch scaling off.

- Text wraps between words. Never break inside a name.
- When a label and value do not fit on one line, the value drops below.
- Use smallest heights, never fixed heights. Notes grow to show everything written.
- These stop growing: tab words at 16 px, large titles at 48 px, calendar numbers at 22 px, emoji and icons at their drawn size.
- In Flutter, prefer `Wrap` and flexible layouts to a `Row` with fixed widths.

## How to work

1. Rebuild the theme from `tokens.json`. Show me the changed values.
2. Rebuild **Today** and **Log visit** only. Stop and show me both in light and dark, and at 200% text.
3. After I approve, do the others in this order: Person, People, Schedule, More, Map, Appearance, then the small parts.
4. Delete widgets that are no longer used. Do not leave them hidden.

## Check each screen before showing it to me

- [ ] Count the filled buttons, large titles and boxes. They match the limits in the README
- [ ] Nothing is said twice
- [ ] Cover the title. It is still clear what to do next
- [ ] At 390 and 320 wide, at 100% and 200% text, and in all four fonts, nothing overlaps, splits or leaves the screen
- [ ] Every icon without a word has a spoken name
- [ ] Every tap target is at least 48 by 48. Calendar days may be narrower on phones under 360 px wide
- [ ] There is a way back or a way to close
- [ ] Remove one more thing. If nobody would miss it, leave it out

Send me pictures of the real app, not descriptions. Say plainly what you could not test.
