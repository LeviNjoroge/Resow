Resow helps Jehovah's Witnesses remember the people they visit. It should feel like a well-made Apple app: quiet, modern and finished. Remove something before adding anything.

## Words

- Write plainly and warmly, in short sentences. "Time to resow with Mary." "Nothing planned today."
- State facts, never blame. Write "Due last Tuesday", not "You missed a visit".
- Start buttons with a verb: "Log visit", "Plan a visit".
- Use sentence case everywhere. No exclamation marks and no all capitals.
- Use "resow" as a verb where it reads naturally, not in every sentence.
- Use invented people in every example.

## Colour

- There are five colour themes: Green (the default), Brown, Blue, Purple and Pink. Each works in light and dark, and each keeps all its shades in one hue.
- Build with the plain names (`accent`, `ink`, `ground`). Never use `brown-accent` and the like directly in a component; the theme swaps them in.
- Set text in `ink` or `ink-soft` on `ground`, `surface` or `surface-tint`.
- `accent` marks the one thing to do, and planted seeds. Give each screen one filled `accent` button.
- `surface-tint` marks one highlighted area per screen.
- `danger` is only for deleting. A late visit uses the word "Overdue" on `ink`.
- `sprout` is decoration. Never set text in it.
- Every state carries a word, so the app works in greyscale.

## Type

Set everything in Inter. Use `large-title` for the screen name, `title` for sections, `body` for reading and `small` for dates and hints. Nothing is smaller than 14 px or lighter than regular. Layouts must hold at 200% text size.

## Space and shape

- Screen edges are `space-20`. Leave `space-32` between sections.
- Group with space first. Use `line` only between rows of a list.
- Fields use `radius-control`, highlighted areas use `radius-group`, and buttons use `radius-round`.
- Do not put cards inside cards. No shadows in the app.
- Everything that can be tapped is at least `space-48` high.

## Seeds

Seeds are Resow's signature. A row of them shows a person's visits: filled when you met, empty when nobody was home, a leaf once it becomes a Bible study. They help people remember. They are never a score, target or streak.

## Screens

- Today, People, Map, Schedule and More each have one screen here, plus a person's page, Log visit and Appearance. Start from them.
- Put a tab's main button at the bottom right, just above the tab bar, where a thumb reaches it. More has none.
- Use plain lists on `ground`. Put a list on `surface` only for settings.
- Open short sets of choices in a sheet from the bottom, never in a new screen.

## Icons

Use Lucide outline icons at 24 px with a 1.75 px line. In the tab bar and on Delete, always pair an icon with a word. Emoji are only for the avatars people choose.

## Motion and focus

- Movement lasts 150 to 250 ms, easing out. Turn it off when the device asks for reduced motion.
- The focus ring is 3 px solid `accent`, set 3 px outside the control. Never remove it.

## On the website

- Use the same colours, type and seeds, with more space.
- The website is always green. Gradients are eased and stay within that hue. Tint shadows green.
- Hang quote marks outside the text, and let highlights run slightly past the words.
- Use `svh` for full-height sections. Nothing scrolls sideways.
- Components from 21st.dev must be restyled with these values before use.

## Logo

The mark is a seedling growing from a mound, held in a loop that returns to it.

- Its own green is `#294C2A`, the same as `accent` in the green light theme. On dark backgrounds use the light green version.
- Use `resow-logo.svg` where the name is not already on screen, and `resow-mark.svg` where it is.
- Keep clear space around it of at least a quarter of its height. Do not show the mark smaller than 24 px, except as the browser icon.
- The app icon, website and store listing are always green on cream. Inside the app, the mark may follow the chosen `accent`.
- Show it on the welcome and About screens only. Do not put it on everyday screens.
- Do not stretch, outline, tilt or add effects to it.
