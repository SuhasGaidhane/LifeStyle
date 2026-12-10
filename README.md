# Life Style Exposure

Flutter app (iOS and Android) for **Life Style Exposure**, an information directory of
urban lifestyle shops, professionals and products in India. It has shop discovery, a social
post feed, paid shop listings (Razorpay), push notifications (Firebase) and an in-app admin panel.
The backend is a PHP REST API at `dev.variaindia.com` and lives outside this repository.

## Documentation

| Doc | Read it for |
|---|---|
| [docs/HANDOVER.md](docs/HANDOVER.md) | **Start here.** Accounts, code layout, compliance features, releasing, day-to-day operations, known issues. |
| [docs/ios-testflight.md](docs/ios-testflight.md) | Building and uploading the iOS app from GitHub Actions (no Mac), signing setup and renewal, troubleshooting. |
| [docs/privacy.html](docs/privacy.html), [docs/terms.html](docs/terms.html) | Privacy policy and terms of use, published with GitHub Pages. |

## Quick start

```bash
fvm use 3.41.4        # or install Flutter 3.41.4
flutter pub get
flutter run
```

Server URL, store IDs and the App Review demo login are in `lib/app/data/api_config.dart`.

## Release iOS

GitHub → **Actions → iOS App Store release → Run workflow**. The build reaches TestFlight in
about 30–45 minutes. See [docs/ios-testflight.md](docs/ios-testflight.md).
