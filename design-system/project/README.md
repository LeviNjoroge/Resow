Resow helps Jehovah's Witnesses remember the people they visit. It should feel like a blank page with the right name on it. If a screen looks busy, something on it is not needed.

## The five rules

1. **Say it once.** "Overdue since Tuesday" needs no Overdue label beside it.
2. **One thing stands out.** Each screen has one large name or title, and at most one filled button.
3. **Space, not boxes.** No cards, tints, outlines or lines around content.
4. **Words, not icons.** Icons appear only in the tab bar and in the small tools at the top of a screen or map.
5. **Hide what is not needed now.** Filters, totals and old visits wait behind a tap.

## Limits for each screen

Count these before calling a screen finished.

- 1 `large-title`, and 1 `title` at most (empty screens may use `title` alone)
- 1 filled button, or none
- 3 text colours: `ink`, `ink-soft` and `accent`
- 2 lines of text for each row in a list
- 0 cards, 0 status labels, 0 section icons

## Words

- Write plainly and warmly, in short sentences. "Pick up at why we can trust the Bible."
- State facts, never blame. Write "Overdue since Tuesday", not "You missed a visit".
- Leave out what the screen already shows: today's date, the screen's purpose, the word "Met" beside a note.
- Start buttons with a verb. Use sentence case. No exclamation marks.
- Use invented people in every example.

## Type

- People can choose one of four fonts, listed below. Modern is the default. Use `large-title` for the screen or person, `title` for the next thing, `body` for the rest and `small` for times and hints.
- Names in lists are `body` in regular weight. Semibold is only for titles, buttons and the chosen option.
- Leave at least `space-4` between a line of `small` and the line above or below it.
- Nothing is lighter than regular.

## Fonts

| Choice | Font | Feels | `large-title` | `title`, `button` | `small` | Letter spacing, `large-title` and `title` |
| --- | --- | --- | --- | --- | --- | --- |
| Modern | Inter | Clean and precise | 700 | 600 | 500 | -0.022em, -0.012em |
| Rounded | Nunito | Soft and friendly | 800 | 700 | 600 | -0.012em, 0 |
| Classic | Source Serif 4 | Like a good book | 700 | 600 | 500 | -0.016em, -0.004em |
| Easy to read | Atkinson Hyperlegible Next | Made for low vision | 700 | 600 | 500 | -0.012em, 0 |

- `body` is 400 in every font.
- **Optical size matters.** Inter and Source Serif 4 have a separate drawing for large text, and it is what makes titles look rich. Set the `opsz` axis to the text size in pixels: 14 to 32 for Inter, 8 to 60 for Source Serif 4.
- One font at a time. Never mix two on a screen, except in the list where people choose.
- If a font lacks a letter, use Inter for it, then the phone's own font.
- Do not ship Apple's San Francisco font. Its licence does not allow it.

## Large text

Every screen must work at 200% text size.

- Text wraps between words, never inside a name.
- When two things no longer fit side by side, the second drops below the first. Nothing overlaps, shrinks or runs off the screen.
- Emoji, icons and tab words have a size limit, and `large-title` stops at 48 px. Notes, list names and buttons keep growing.
- Boxes have a smallest height, never a fixed one.
- Calendar numbers stop at 22 px so seven columns fit. If they still do not fit, show a plain list of days.

## Colour

- There are five colour themes: Green (the default), Brown, Blue, Purple and Pink, each in light and dark.
- Backgrounds stay almost white or almost black. The theme shows in `accent` only.
- `accent` is for the filled button, plain-word buttons, the chosen tab and small marks.
- `surface-tint` is only for the track behind a switch.
- `danger` is only for the words "Hold to delete" and "Delete".
- `sprout` is only for the website and artwork.
- Build with the plain names. Never use `brown-accent` and the like in a component.

## Space and shape

- Screen edges are `space-20`. Leave `space-32` between groups, and more around the most important thing.
- Buttons use `radius-round`. Nothing else in the app needs a shape, apart from the switch and messages.
- Everything that can be tapped is at least `space-48` high and wide. On phones narrower than 360 px, calendar days may be slightly narrower.
- No shadows, except a soft green-tinted one under **Add study**, which floats above the list.

## Icons and emoji

Use Lucide outline icons at 24 px with a 1.75 px line. An icon without a word always has a spoken name for screen readers. Emoji are the pictures people choose for each other. Show them on Studies, the map and a person's page, without a circle behind them except on the map.

## Motion and focus

- Movement lasts 150 to 250 ms, easing out. Turn it off when the device asks for reduced motion.
- In the app, a new page glides in from the side while the one below moves a little the other way. A page that answers a question rises. Tabs slide a little towards the one chosen.
- On the website, movement may be larger and follow the scroll. The app's screens are shown in a plain phone, drawn in CSS, that is no real maker's model.
- The focus ring is 3 px solid `accent`, set 3 px outside the control. Never remove it.

## On the website

- Use the same restraint and green, with even more space.
- Set text in `-apple-system, BlinkMacSystemFont, Inter, sans-serif`. Apple devices then show their own system font, and everyone else sees Inter.
- Gradients are eased and stay within one hue. Tint shadows green.
- Hang quote marks outside the text, and let highlights run slightly past the words.
- Use `svh` for full-height sections. Nothing scrolls sideways.
- Restyle anything from 21st.dev with these values before use.

## Logo

- The mark is a seedling growing from a mound, held in a loop. Its green is `#294C2A`. On dark backgrounds use the light green version.
- Use `resow-logo.svg` where the name is not already on screen, and `resow-mark.svg` where it is.
- Keep clear space of at least a quarter of its height. Do not show it smaller than 24 px, except as the browser icon.
- The app icon, website and store listing are always green on cream. In the app, show the mark on the welcome and About screens only.
- Do not stretch, outline, tilt or add effects to it.
