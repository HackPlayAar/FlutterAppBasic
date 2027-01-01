# MyApp handoff

## Goal

A Flutter offers app showing sample offers from popular brands such as Subway. It uses Supabase for authentication and user data and a Python FastAPI backend for offers, deployed on Render.

## Current project

- Workspace on Windows: `D:\InternShip\myapp`.
- `lib/main.dart` initializes Supabase and routes signed-in users to the landing page.
- `lib/login.dart` handles email/password sign-in and sign-up and Google OAuth via a callback.
- `lib/landing_page.dart` contains the home screen, category cards, offers, and navigation.
- `lib/location_picker.dart` handles location selection and saved addresses.
- `lib/settings.dart` handles profile edits, avatar upload, and sign-out.
- `lib/offers_api.dart` fetches `/offers` and defines the Flutter `Offer` model.
- `lib/offer_search_Page.dart` contains the search screen and category chips.
- `backend/main.py` wires the FastAPI app. `offers.py` has offer routes, `schemas.py` has Pydantic models, and `database.py` manages SQLite and daily demo offers.
- `supabase/migrations/` contains the address table migration.
- Render base URL previously used: https://flutterappbasic.onrender.com . Check `/health` and `/offers` when troubleshooting deployment.

## Current status

- Search and category chips (All, Food, Transport) have been added in the working tree.
- Search matches brand, title, category, and description. Category and text filters are combined locally.
- The current search file has a compile issue. Rename `final result` to `final results` to match its later uses, and add the missing comma after the conditional message in the empty-state `Text` widget.
- The home category cards were previously inert and used different labels from the backend. Check their current wiring before connecting them to search.
- The backend supports `/offers?category=Food` and `/offers/{id}`. Daily demo offers currently use Food and Transport. SQLite data on Render may be ephemeral.
- Supabase setup was reported complete by the user. Verify live configuration if authentication or uploads fail.
- The working tree already had user edits in `lib/offer_search_Page.dart` when this handoff was created. Preserve them.

## Suggested next steps

1. Fix the search screen compile issues, then run `flutter analyze` and test search plus each chip.
2. Connect home category cards to the search screen with an initial category and align labels with backend data.
3. Add an offer details screen using the backend offer ID.
4. Add pull-to-refresh, expiry dates, and saved offers with Supabase row-level security.
5. Consider location-based offers, recently viewed offers, reminders, and an admin workflow later.

## Useful commands

From the project root in PowerShell:

```powershell
flutter pub get
flutter analyze
flutter devices
flutter run --dart-define-from-file=.env --dart-define=OFFERS_API_URL=https://flutterappbasic.onrender.com
```

For local FastAPI development:

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

For an Android emulator, use `--dart-define=OFFERS_API_URL=http://10.0.2.2:8000`. A physical phone needs the computer's reachable LAN IP and firewall access, or use Render. Android may require a debug cleartext configuration for local HTTP.

## Notes for the next chat

The user usually wants step-by-step code to type manually. Ask for clarification only if needed. Check current file contents before giving snippets because the user may have changed them since this handoff. No application files were changed while writing this handoff.
