# FixMate Mobile

Flutter mobile app for the FixMate local service marketplace.

## Phase 7 Scope

This phase sets up the mobile foundation only:

- Flutter app entry and `MaterialApp.router`
- Riverpod provider scope
- GoRouter navigation
- Clean marketplace theme
- Dio API client with auth token interceptor
- Secure token storage
- Shared preferences local storage
- Reusable UI widgets
- Splash, onboarding, auth, customer home, provider dashboard, and profile placeholder screens

Backend APIs are not fully connected yet. That starts in Phase 8.

## Run Locally

```bash
flutter pub get
flutter run
```

Use a custom backend URL when needed:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api
```

For Android emulators, use your machine IP or `10.0.2.2` instead of `localhost`:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

## Verification

```bash
flutter analyze
flutter test
```

Both commands passed at the end of Phase 7.
