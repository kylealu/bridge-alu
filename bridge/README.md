# Bridge

Bridge is a Flutter and Firebase mobile app that connects African Leadership University (ALU) students with student-led startups in the ALU ecosystem. Startups post short, scoped opportunities; students discover them, apply, and track their application status in real time.

- Demo video: https://drive.google.com/drive/folders/1XTBf9wia_Z2OsP1366C492sppyB8P3tg?usp=drive_link
- Repository: https://github.com/kylealu/bridge-alu

## Roles

- Student: discovers and searches opportunities, applies, tracks live status, keeps a profile.
- Startup representative: registers a venture, gets verified by an admin, then posts and manages opportunities and applicants.

## Features

- Role-aware authentication and onboarding (email/password and Google), restricted to ALU email domains.
- Admin verification: only ALU-recognised startups can post.
- Full CRUD on opportunities (create, read, update, close, delete).
- Discovery with search and filters by category, skill, commitment, and location.
- Application submission with a live, real-time status (Applied, Under review, Accepted, Declined).
- Firestore streams for real-time updates, plus server-side security rules.

## Tech stack

- Flutter (Material 3)
- Firebase Authentication and Cloud Firestore
- State management: BLoC / Cubit (`flutter_bloc`)
- Architecture: feature-first, with the UI depending on repository interfaces and Firebase behind them

## Architecture

```
Widgets (screens)
    -> Cubits (AuthCubit, DiscoveryCubit)      state management
    -> Repository interfaces                    UI depends only on these
    -> Firebase implementations
    -> Firebase Auth + Cloud Firestore          snapshots() streams flow back
```

Feature-first layout under `lib/`: `core/`, `models/`, `repositories/`, and one folder per feature under `features/` (auth, home, opportunities, applications, startups, profile).

## Getting started

1. `flutter pub get`
2. Add your own Firebase project with `flutterfire configure` (generates `lib/firebase_options.dart`).
3. In the Firebase console, enable Email/Password and Google sign-in, create a Cloud Firestore database, and publish the rules in `firestore.rules`.
4. Android: set `minSdk = 23` in `android/app/build.gradle.kts`.
5. `flutter run`

## Tests

`flutter test` runs a widget test (PillButton), a state-filter unit test (DiscoveryState), and a Cubit test (AuthCubit with a mocked repository).

## Security

Access is enforced server-side in `firestore.rules`: profiles are private to their owner and require an ALU email, only verified startups can post, students touch only their own applications, and only the owning startup changes an application's status. The Firebase API key in the client is a project identifier, not a secret; security is enforced by Authentication and these rules.

## Author

Kyle Konan, African Leadership University.
