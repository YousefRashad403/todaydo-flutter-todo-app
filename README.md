# todaydo · ورق ووقت

An Arabic-first to-do app for Android, built with Flutter. Add an idea, mark it done, edit it, throw it away. Everything stays on the phone: no account, no server, no network calls.

Built as a Mobile Computing course project, and kept small enough to actually finish.

The written report walks through the whole app, file by file: **[docs/todaydo-report.pdf](docs/todaydo-report.pdf)**

## What it does

- Add a task through a dialog built for Arabic input
- Edit any task's text in place
- Tap the circle to mark a task done; tapping a done task again removes it
- Delete a task outright with the bin icon
- Two counters at the top: every idea, and how many are done
- An empty state that asks for the first task instead of showing a blank list
- Right-to-left layout throughout, an Arabic serif face, and a muted palette: dark green ink, sage, cream paper, clay for the one destructive action

## Stack

- **Flutter 3 / Dart 3**
- **Provider** for state: a single `ChangeNotifier` owns every read and write
- **Hive** (`hive`, `hive_flutter`) for offline storage, with a hand-written `TypeAdapter` that turns a `Todo` into bytes and back
- **Material 3**, themed with `ColorScheme.fromSeed` and a custom colour set
- **Android only** (Kotlin host, package `com.example.todaydo`)

## Run it

You need Flutter 3.x and a working Android toolchain.

```bash
flutter pub get
flutter run
```

Two things that are not in the repo, on purpose:

- `android/local.properties` holds the path to your own Flutter SDK. Copy the example and point it at yours, or let `flutter run` create it:

```bash
cp android/local.properties.example android/local.properties
# then edit flutter.sdk to your SDK path
```

- On macOS or Linux the Gradle wrapper may arrive without its execute bit, because it was added through the browser. Once per clone:

```bash
chmod +x android/gradlew
```

## Project layout

```
lib/main.dart      the whole app: colours, model, Hive adapter, provider, UI
android/           platform scaffolding, package com.example.todaydo
docs/              the project report (PDF)
pubspec.yaml       dependencies: provider, hive, hive_flutter
```

## Notes

- Storage is local only. Hive opens one box, `todosBox`, in the app's documents directory.
- The app is deliberately one file. Splitting it into `model/`, `state/` and `ui/` is the obvious next step, not something that is half done here.
- No tests yet.
