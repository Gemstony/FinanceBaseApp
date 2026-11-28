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
For Chrome development, the default API host is `http://127.0.0.1:8000`; the
app adds the `/api/v1/` prefix automatically. Run with the default:

```sh
flutter run -d chrome
```

Override the host or port at run time with `API_BASE_URL` (the value can be a
host root or a full `/api/v1` URL):

```sh
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:9000
```

For an Android emulator, use `http://10.0.2.2:8000`. Production builds must set
`APP_ENV=production` and provide the real HTTPS API host. The repository does
not yet identify a production domain, so the app intentionally refuses to use
an invented production URL.
Do not put secrets in compile-time definitions.
