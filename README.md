# BitKit

BitKit is a local-first Flutter toolbox for everyday developer chores. It collects small utilities for converting data, encoding and decoding text, formatting structured documents, testing expressions, generating values, and inspecting colors in a single desktop-style app.

The app is built for quick, offline workflows: paste something in, inspect or transform it, then copy the result back out. The current UI uses a DevToys-inspired layout with a searchable tool list, collapsible side navigation, compact panels, and English/Simplified Chinese localization.

## Features

- Converters: JSON/YAML, code string extraction, date/time, number bases
- Encoders and decoders: HTML, URL, Base64, JWT, QR code
- Formatters: JSON, SQL, XML
- Generators: hashes, Lorem Ipsum, passwords
- Testers: regular expressions, JSONPath
- Text tools: Markdown preview, text diff, case conversion, text statistics
- Color tools: color picker, Material palette browser
- Local settings for theme mode, language, and clipboard suggestions

## Platforms

BitKit has Flutter platform projects for:

- Android: `org.xobo.bitkit`
- iOS: `org.xobo.bitkit`
- macOS: `org.xobo.bitkit`
- Windows

macOS and iOS release builds must be produced on macOS with Xcode installed. Windows debug builds can be produced from this repository on Windows.

## Development

Requirements:

- Flutter SDK 3.29.x or compatible
- Dart SDK bundled with Flutter
- Visual Studio for Windows desktop builds
- Xcode for macOS/iOS builds

Common commands:

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run
```

If `flutter test` cannot connect to `flutter_tester` because local traffic is going through a proxy, set localhost bypasses first:

```powershell
$env:NO_PROXY='localhost,127.0.0.1,::1'
$env:no_proxy='localhost,127.0.0.1,::1'
flutter test -j 1
```

## Build

Windows debug build:

```bash
flutter build windows --debug
```

macOS release build, on macOS:

```bash
flutter build macos --release
```

iOS release build, on macOS:

```bash
flutter build ios --release
```

## Notes

- BitKit does not require a backend for its current tools.
- Clipboard suggestions are local and only inspect clipboard text when the app resumes.
- Generated localization files live under `lib/app/l10n/generated`.
