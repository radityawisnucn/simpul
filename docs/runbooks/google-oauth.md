# Runbook: Google OAuth client for Simpul

Owner steps to enable Google Sign-In. Client IDs are not secrets, but keep them out of git: they live in `.env` (ignored) and in build commands.

## Local web (needed for TKT-04)

1. Open Google Cloud Console and create a project (for example `simpul-dev`).
2. APIs & Services > OAuth consent screen: user type External, publishing status Testing. Add your own Google account under Test users.
3. APIs & Services > Credentials > Create credentials > OAuth client ID > Application type Web application.
   - Authorized JavaScript origins: `http://localhost:5050`
   - No redirect URI is needed (ID token flow).
4. Copy the client ID (`...apps.googleusercontent.com`).
5. API: in `.env` set `GOOGLE_CLIENT_IDS=<web id>` (comma-separate more IDs later), then restart the API or `make stack-up`.
6. App: run or build with `--dart-define=GOOGLE_WEB_CLIENT_ID=<web id>`, for example `flutter run -d chrome --web-port 5050 --dart-define=GOOGLE_WEB_CLIENT_ID=<web id>`. Open the app at `http://localhost:5050` (not 127.0.0.1).

Without the ID, the Google button cannot sign in; email login keeps working.

## Later (TKT-02D: staging and production)

- Add the staging and production web origins to the same Web client (or use a separate project per environment: staging has its own Google OAuth client, spec 15.1).
- Android: create an OAuth client of type Android with the package name (`id.simpul.simpul`, and `id.simpul.simpul.staging` for the staging flavor) and the SHA-1 of the signing keystore (debug and release differ). The app still passes the Web client ID as `serverClientId`, so tokens carry the web audience; put the web ID in `GOOGLE_CLIENT_IDS`.
- Move the consent screen out of Testing before real users sign in.
- Set `GOOGLE_CLIENT_IDS` in the environment's secrets; the API refuses to start outside local without it.
