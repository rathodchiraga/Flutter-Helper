# Useful Commands for Flutter & CMD

A quick reference for daily Flutter development. Replace names such as `my_app` and `package_name` with your own.

## Contents

- [Command Line (CMD)](#command-line-cmd)
- [Setup & Create](#setup--create)
- [Run](#run)
- [Check & Fix](#check--fix)
- [Packages](#packages)
- [Code Generation](#code-generation)
- [Build](#build)

## Command Line (CMD)

| Command | Description |
|---|---|
| `cd folder_path` | Go into a folder |
| `cd ..` | Go up to the parent folder |
| `dir` | List files and folders |
| `mkdir folder_name` | Create a folder |
| `mkdir folder1 folder2 folder3` | Create multiple folders |
| `mkdir assets\images` | Create the images folder |
| `mkdir assets\fonts` | Create the fonts folder |
| `code .` | Open the current folder in VS Code |

> CMD uses `\` in folder paths. On macOS or Linux, use `mkdir -p assets/images`.

Remember to list your assets and fonts in `pubspec.yaml`.

## Setup & Create

| Command | Description |
|---|---|
| `flutter doctor` | Check your Flutter setup |
| `flutter --version` | Show the Flutter and Dart versions |
| `flutter create my_app` | Create a new app |

## Run

| Command | Description |
|---|---|
| `flutter devices` | List connected devices |
| `flutter run` | Run the app |
| `flutter run -d chrome` | Run in Chrome |
| `flutter run --profile` | Check performance (use a physical device) |

## Check & Fix

| Command | Description |
|---|---|
| `flutter analyze` | Find errors and warnings |
| `flutter test` | Run tests |
| `dart fix --dry-run` | Preview proposed fixes |
| `dart fix --apply` | Apply fixes (changes your code, so commit first) |

## Packages

| Command | Description |
|---|---|
| `flutter pub get` | Fetch dependencies |
| `flutter pub outdated` | Check for newer versions |
| `flutter pub upgrade` | Upgrade within the allowed versions |
| `flutter pub add package_name` | Add a package |
| `flutter pub add dev:package_name` | Add a dev dependency |
| `flutter pub remove package_name` | Remove a package from `pubspec.yaml` |

## Code Generation

For JSON serialization:

```bash
flutter pub add json_annotation dev:build_runner dev:json_serializable
```

| Command | Description |
|---|---|
| `dart run build_runner build` | Generate code once |
| `dart run build_runner watch` | Regenerate when files change |

> These commands can overwrite or remove generated files such as `*.g.dart`. Do not edit those files by hand, and commit your work first.

## Build

| Command | Description |
|---|---|
| `flutter build apk --release` | Android APK for direct install |
| `flutter build appbundle --release` | Android App Bundle for Google Play |
| `flutter build ipa --release` | iOS build for the App Store (needs a Mac) |
| `flutter build web --release` | Web app (CanvasKit renderer) |
| `flutter build web --wasm` | Web app compiled to WebAssembly |
