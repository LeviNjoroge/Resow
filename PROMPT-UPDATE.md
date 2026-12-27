# Update prompt: Supabase and the design system

Paste this after the main prompt in `PROMPT.md`. Where the two disagree, this one wins.

---

The plan for Resow has changed. Read these files before doing anything else:

- `docs/PRD.md`: what to build
- `docs/TRD.md`: how it is built
- `docs/APP_FLOW.md`: screens, flows and error messages
- `docs/UI_UX_BRIEF.md`: principles, screens and references
- `design-system/project/README.md` and `tokens.json`: how it looks, with exact values
- `docs/BACKEND_SCHEMA.md`: phone database, Supabase tables and functions
- `docs/IMPLEMENTATION_PLAN.md`: order of work and the gate for each phase

If two documents conflict, stop and ask me. Do not choose silently.

## What has changed

1. **Supabase is the server.** It handles locked share packages and web reminder times. It never receives a readable record.
2. **There is no login at launch.** It is planned for version 2. Do not add accounts, an email field, Supabase Auth or a login screen. A share is cancelled with the private token kept on the phone that made it.
3. **There is no cloud backup.** Users export a locked file themselves.
4. **There is a design system.** It replaces the earlier colour and type values. Mobbin is not used.
5. **There are five colour themes.** Green is the default, with Brown, Blue, Purple and Pink, each in light and dark. Build one theme object per colour and mode from `tokens.json`: green uses the plain names, and the others swap in `brown-accent`, `blue-accent` and so on. Widgets read only the plain names. Mode defaults to System. Save both choices on the device, apply them at once, and test contrast in all ten.
6. **The logo is final.** Use the files in `brand/`. Set the Android adaptive icon from `android-foreground-1024.png` on `#FEFAEB`, and the themed icon from `android-monochrome-1024.png`. Never redraw it.
7. **There are legal documents.** Use the exact text in `compliance/in-app-wording.md`. Sharing and handing over need a tick that the person agreed, empty every time. Put Privacy policy, Terms, Notices and Licences under More, About, readable offline. If your code would make any statement in `legal/privacy-policy.md` untrue, stop and tell me.
8. **21st.dev components are React.** Use them directly on the marketing website only. The Android app and the web app are both Flutter, so use 21st.dev there as a visual reference and build the widgets in Flutter. Do not add React to the app.

## Tools

Check which of these are connected and tell me what is missing. Carry on without a missing tool where you can.

| Tool | Use it for |
| --- | --- |
| Dart and Flutter plugin | App code, tests and inspecting the running app |
| Figma (optional) | Screens I share with you |
| Supabase MCP | Documentation, the test project and security checks. Never the live project without asking me |
| 21st MCP | Website components |
| Maestro | Tapping through finished screens |

## Design work

For each main screen:

1. Read the design system's rules, then open that screen in `design-system/project/components/` (such as `PeopleScreen`) with its README. Match its layout and wording. The people in it are invented.
2. Look at the free references in the design brief. Write three patterns to use and one to avoid in `docs/design/research.md`, with links.
3. Build Today and Log visit first. Wait for my approval before the other screens.
4. Take every colour, size and space from the theme made from `tokens.json`. If a value is missing, ask me instead of inventing one. Build the screen, including empty, loading, error and long-text states.
5. Look at the result on a phone-sized screen in light and dark. Remove one thing that is not needed.

Never copy a screen, illustration, icon or piece of text from another app.

## Supabase work

- Start only in Phase 7. The app must be useful without it.
- Develop against a local Supabase. Use the migration in `docs/BACKEND_SCHEMA.md` as the starting point, and rerun its tests before changing it.
- Apps call Edge Functions only. They never read or write tables directly.
- The app contains only the project URL and the publishable key. The secret key stays on the server.
- Validate every request, limit its size and rate, and return the same answer for every failed link.
- Run the Supabase security checks after each database change and show me any warning.
- Never log request bodies, tokens, links or push addresses.
- If a feature seems to need a name, address or note on the server, stop and ask me.

## Start now with Phase 0

Read the documents. Then give me:

1. Any contradictions or gaps you found.
2. The tools you can and cannot reach.
3. The packages you propose, with the date of each one's last release and its Android and web support.
4. A short plan for Phases 0 and 1.

Wait for my approval before writing code.
