# financebaseapp

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## API configuration

The app reads `APP_ENV` and `API_BASE_URL` from Dart compile-time definitions.
The development default targets a Laravel server running on the Android
emulator host (`http://10.0.2.2:8000/api/v1/`). Override it for another device
or local server:

```sh
flutter run --dart-define=APP_ENV=development --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1/
```

Production builds must set `APP_ENV=production` and provide the real HTTPS API
URL ending in `/api/v1/`. The repository does not yet identify a production
domain, so the app intentionally refuses to use an invented production URL.
Do not put secrets in compile-time definitions.
