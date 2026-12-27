# Update prompt: design tools, Supabase and optional login

Paste this after the main prompt in `PROMPT.md`. Where the two disagree, this one wins.

---

The plan for Resow has changed. Read these files before doing anything else:

- `docs/PRD.md`: what to build
- `docs/TRD.md`: how it is built
- `docs/APP_FLOW.md`: screens, flows and error messages
- `docs/UI_UX_BRIEF.md`: look, colours, type and design research
- `docs/BACKEND_SCHEMA.md`: phone database, Supabase tables and functions
- `docs/IMPLEMENTATION_PLAN.md`: order of work and the gate for each phase

If two documents conflict, stop and ask me. Do not choose silently.

## What has changed

1. **Supabase is the server.** It handles locked share packages, web reminder times and optional login. It never receives a readable record.
2. **Login is optional.** Every feature except seeing pending shares from another device works signed out. The login screen must say that an account does not back up records.
3. **There is no cloud backup.** Users export a locked file themselves.
4. **Mobbin is for design research.** Look for patterns, then design something original.
5. **21st.dev components are React.** Use them directly on the marketing website only. The Android app and the web app are both Flutter, so use 21st.dev there as a visual reference and build the widgets in Flutter. Do not add React to the app.

## Tools

Check which of these are connected and tell me what is missing. Carry on without a missing tool where you can.

| Tool | Use it for |
| --- | --- |
| Dart and Flutter plugin | App code, tests and inspecting the running app |
| Mobbin MCP | Phase 1 research |
| Figma | The agreed screens |
| Supabase MCP | Documentation, the test project and security checks. Never the live project without asking me |
| 21st MCP | Website components |
| Maestro | Tapping through finished screens |

## Design work

For each main screen:

1. Search Mobbin for the patterns listed in the design brief. Review five to eight examples.
2. Write three patterns to use and one to avoid in `docs/design/research.md`, with links.
3. Design two clearly different directions for Today and Log visit. Wait for my choice.
4. Build the theme from the values in the brief, then the screen, including empty, loading, error and long-text states.
5. Look at the result on a phone-sized screen in light and dark. Remove one thing that is not needed.

Never copy a screen, illustration, icon or piece of text from Mobbin.

## Supabase work

- Start only in Phase 7a. The app must be useful without it.
- Develop against a local Supabase. Use the migration in `docs/BACKEND_SCHEMA.md` as the starting point, and rerun its tests before changing it.
- Apps call Edge Functions only. They never read or write tables directly.
- The app contains only the project URL and the publishable key. The secret key stays on the server.
- Validate every request, limit its size and rate, and return the same answer for every failed link.
- Run the Supabase security checks after each database change and show me any warning.
- Never log request bodies, tokens, links, email addresses or push addresses.
- If a feature seems to need a name, address or note on the server, stop and ask me.

## Login work

- Start only in Phase 7b, after sharing works.
- Use a one-time email code. No passwords.
- Signing out or deleting an account must not touch records on the phone.
- Provide account deletion in the app and on a web page.
- Test every feature signed out before calling this finished.

## Start now with Phase 0

Read the documents. Then give me:

1. Any contradictions or gaps you found.
2. The tools you can and cannot reach.
3. The packages you propose, with the date of each one's last release and its Android and web support.
4. A short plan for Phases 0 and 1.

Wait for my approval before writing code.
