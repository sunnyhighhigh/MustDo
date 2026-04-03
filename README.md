# Must Do App

A lightweight Flutter to-do app focused on the tasks that matter most, now prepared for Firebase Authentication and Firebase Hosting.

## What it includes

- A clean Material 3 interface
- Email/password sign-in flow with Firebase Auth
- Firebase Hosting config for a Flutter web deploy
- Quick task entry from the main screen
- Tap-to-complete task cards

## Run locally

1. Make sure Flutter is installed and available on your `PATH`.
2. Run `flutter pub get`
3. Run `flutter run`

## Firebase setup

1. Create a Firebase project.
2. Enable `Authentication > Sign-in method > Email/Password` in Firebase.
3. Install the Firebase CLI and FlutterFire CLI.
4. Run `firebase login`
5. Run `flutterfire configure --project <your-firebase-project-id>`
6. Replace the placeholder values in [firebase_options.dart](/d:/must_do_app/lib/firebase_options.dart) or let `flutterfire configure` overwrite that file.
7. Set `DefaultFirebaseOptions.isConfigured` to `true`.

## Deploy to Firebase Hosting

1. Run `flutter build web`
2. Copy [.firebaserc.example](/d:/must_do_app/.firebaserc.example) to `.firebaserc` and set your real Firebase project id
3. Run `firebase deploy`

## Deploy to GitHub Pages

1. Push this project to the `main` branch of `https://github.com/sunnyhighhigh/MustDo.git`
2. In GitHub, open `Settings > Pages`
3. Set `Source` to `GitHub Actions`
4. Push again or run the `Deploy GitHub Pages` workflow manually
5. Your Pages URL will be `https://sunnyhighhigh.github.io/MustDo/`

## Firebase Auth note for GitHub Pages

If you want Firebase sign-in to work on GitHub Pages too, add `sunnyhighhigh.github.io` to Firebase Authentication authorized domains in project `mustdo-38007`.

## Test

Run `flutter test`
