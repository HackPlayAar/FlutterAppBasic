# Project instructions

## Working with Aarav

- Explain things in simple English with short, numbered steps.
- When Aarav asks for code to write manually, provide the code and exact file and placement. Leave project files unchanged unless he asks you to edit them.
- Use the current files as the source of truth. Check existing code before suggesting replacements.
- Keep changes scoped to the requested feature and preserve existing user edits.
- Never print or commit `.env` contents, Supabase secrets, passwords, or service-role keys.

## Project conventions

- Flutter code lives in `lib/`. Reuse the existing theme and widgets where practical.
- FastAPI code lives in `backend/`. Keep routes, schemas, and database logic in separate modules imported by `main.py`.
- Supabase migrations live in `supabase/migrations/`. Use row-level security for user-owned data.
- Flutter configuration uses `--dart-define-from-file=.env`. Use only a publishable/anon Supabase key in the client.
- Run `flutter analyze` after Dart changes when practical. Report any checks that could not be run.

See `HANDOFF.md` for the current feature status and next steps.
