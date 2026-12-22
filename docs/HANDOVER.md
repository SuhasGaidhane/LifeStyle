# Life Style Exposure – project handover

Everything a new owner or developer needs to run, change, release and support
the app without help from the previous team.

> **Secrets are not in this repository** (it is public). Passwords, signing keys,
> the App Store Connect API key, and the server security findings are in a private
> handover pack: the `ios-signing` folder, which includes `PRIVATE-HANDOVER.md`. Since 21 Dec 2026 the iOS
> releases are signed with the files in `ios-signing-2026-12` instead (see [ios-testflight.md](ios-testflight.md)). Get it
> from the previous owner through a secure channel such as a password manager or an
> encrypted drive.

---

## 1. What the app is

**Life Style Exposure** ("Lifestyle" on the home screen) is an information directory
of urban lifestyle shops, professionals and products in India.

- **Discover tab:** banners, service categories (premium and free) and shop listings by service, state and city.
- **Post tab:** a social feed where users post photos and videos, like, comment and follow. Users can report posts and block users.
- **Profile tab:** profile, Add Shop (paid listing through Razorpay), My Shops, My Posts, Contact Us, Privacy Policy, Terms, Logout and Delete Account.
- **Admin panel:** shown only to users with `is_admin = 1`. It manages users, shops, services, banners, locations, contact messages (including post reports) and app versions.
- Sign-in uses a mobile number and a one-time code (OTP) sent by **WhatsApp**. New numbers are registered automatically.

| | |
|---|---|
| Flutter package | `lifestyle`, version in `pubspec.yaml` (currently `1.0.1+23`) |
| iOS bundle ID | `com.varia.lifestyle` (iPhone only, iOS 15+) |
| Android application ID | `com.varia.lifestyle` (minSdk 24, targetSdk 36) |
| App Store app | "Life Style Exposure", Apple ID `6810941305` |
| Apple developer team | `C5RQGRY926` |
| Firebase project | `lifestyle-exposure` (push notifications) |
| Backend API | `https://dev.variaindia.com` (PHP REST API, not in this repo) |
| Privacy policy | <https://vaibhavghugase.github.io/lifestyle-policies/privacy.html> (App Store Connect and the app) |
| Terms of use | <https://vaibhavghugase.github.io/lifestyle-policies/terms.html> |
| Support / account deletion | <https://vaibhavghugase.github.io/lifestyle-policies/support.html>, `…/delete-account.html` |
| Policy pages repo | `vaibhavghugase/lifestyle-policies` (GitHub Pages from `main`). Edit the pages there; `docs/*.html` here are old copies. `lifestyle-policies/` here is a copy of that repo (21 Dec 2026); the live pages are still served from vaibhavghugase's repo. |

---

## 2. Accounts and who needs access

Transfer or share each of these at handover:

| Service | What it's for | What to hand over |
|---|---|---|
| **Apple Developer / App Store Connect** (team C5RQGRY926) | Certificates, TestFlight, App Store listing | Add the new owner as a user (Admin or App Manager). Change the review contact on the version page. |
| **GitHub** `SuhasGaidhane/LifeStyle` (earlier `vaibhavghugase/LifeStyle`) | Code and the iOS build workflow. The legal pages are still published from `vaibhavghugase/lifestyle-policies` | Admin access. The six iOS secrets are set on `SuhasGaidhane/LifeStyle` (21 Dec 2026). |
| **Backend server** `dev.variaindia.com` | API, database, admin data, privacy policy page | Server/hosting login and database access, from whoever runs it. |
| **Firebase** `lifestyle-exposure` | Push notifications (FCM) | Add the new owner in Firebase console → Project settings → Users. |
| **Razorpay** | Payments for shop listings | Dashboard access. API keys live on the server; the app gets `key_id` from it. |
| **WhatsApp OTP provider** | Login codes | Configured on the server. |
| **Google Play Console** | Android app | Add the new owner. The upload keystore (`android/key.properties` + `.jks`) is **not** in git. Get it from the previous owner. |

---

## 3. Code layout

```
lib/
  main.dart                    app start: GetStorage, Firebase, GetX bindings
  app/
    data/api_config.dart       ★ server URL, store IDs, legal URLs, App Review demo login
    data/models.dart           UserModel, PostModel, … (JSON parsing)
    services/api_service.dart  every REST call (GET/POST/PUT/DELETE + multipart uploads)
    services/session_service.dart   logged-in user, saved in GetStorage
    services/notification_service.dart  Firebase Messaging + local notifications
    services/app_update_service.dart    "Update available / required" dialog
    controllers/               GetX controllers (auth, posts, shops, admin, …)
    modules/                   screens: auth, home, data (Discover), post, profile, shop, admin
    routes/                    named routes (app_routes.dart, app_pages.dart)
    theme/, widgets/, utils/   colours, shared widgets, share helpers, location helper
ios/                           Xcode project, Podfile (raises all pods to iOS 15), Info.plist
android/                       Gradle project, google-services.json
.github/workflows/ios-app-store.yml   build, sign and upload iOS (no Mac needed)
.github/scripts/               helpers used by that workflow
scripts/ios_signing.sh         makes iOS signing files on Windows/Linux
docs/                          this handover, iOS release guide, privacy/terms pages
```

Stack: Flutter (CI uses **3.41.4**), GetX (state and routing), `http`, GetStorage,
Firebase Messaging, Razorpay, image_picker/cropper, pro_image_editor, video_player and geolocator.

Every API response is wrapped as `{success, message, data}`. `ApiService` returns `data`, or
throws `ApiException(message, statusCode)`.

---

## 4. Running the app locally

1. Install Flutter. The CI builds with **3.41.4**; `fvm use 3.41.4` keeps you on the same version.
   A newer Flutter will change `pubspec.lock` and `analysis_options.yaml`, so don't commit those changes by accident.
2. `flutter pub get`
3. Android: `flutter run`. For a release build you need `android/key.properties`
   (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) and the keystore file.
4. iOS needs a Mac to run locally. Without one, use the GitHub workflow (section 6) and test through TestFlight.
5. The app always talks to the live server in `api_config.dart`. There is no separate test server.

---

## 5. App Store compliance features (don't remove these)

They were added so the app passes App Review. Removing any of them is likely to get the app rejected.

| Feature | Where | Why |
|---|---|---|
| **Report post** (8 reasons) | `post_tab.dart` (⋯ menu → `_ReportSheet`), `PostController.reportPost` | Guideline 1.2 (user-generated content). The report is sent through `POST /contact` with the subject `Post report: <reason>`, so it appears in **admin panel → contact messages**. If offline, it's queued on the phone and sent on the next feed load. |
| **Block user** | same menu, `PostController.blockUser` | Guideline 1.2. Stored on the phone (GetStorage, per logged-in user) and filtered out of the feed. The server has no block endpoint yet. |
| **Delete Account** | Profile tab, `AuthController.deleteAccount` | Guideline 5.1.1(v). Calls `DELETE /users/{id}` (also deletes shops), then logs out. |
| **App Review demo login** | `ApiConfig.reviewMobile` / `reviewOtp`, `AuthController._reviewAccount` | Reviewers can't receive WhatsApp codes. The fixed number and code in `api_config.dart` load the "App Review" account, and recreate it if deleted. The number starts with 5, so it can't be a real Indian mobile number. **Keep it working whenever a new version is in review.** |
| **Privacy Policy and Terms links** | login screen, Profile tab | Required. The Terms contain the zero-tolerance clause Apple asks for. |
| **Store links in shares** | `utils/post_share.dart` (`kGetTheAppText`), used by `shop_share.dart` | Since 22 Dec 2026 every shared post and shop lists both the Play Store and the App Store link, on both platforms (owner's request). Guideline 2.3.10 discourages mentioning other platforms in an iOS app. If App Review objects, make the iOS share list only `kAppStoreLink`. |
| `NSLocationAlwaysAndWhenInUseUsageDescription`, `ITSAppUsesNonExemptEncryption=false` | `ios/Runner/Info.plist` | ITMS-90683, and it skips the encryption question on each upload. |
| **UIScene lifecycle** | `ios/Runner/AppDelegate.swift`, `Info.plist` → `UIApplicationSceneManifest` | iOS 27 stops apps without it at launch (rejection of build 18, 9 Dec 2026). |
| **No paywall on iOS; Add Shop payment switch** | `utils/store_policy.dart` (`isAppStoreBuild`, `kIosShopPayments`), Add Shop, `ShopController.submitListingRequest` | Guideline 3.1.1. On iOS premium services are open to all. **Since 22 Dec 2026 (owner's request) `kIosShopPayments = true`: Add Shop on iPhone shows prices and takes live Razorpay payment, like Android.** Apple may reject the app for this. If it does, set `kIosShopPayments = false`: Add Shop then sends a free *listing request* (admin panel → Contact messages, subject `Shop listing request: …`), with no prices, and you create the shop from the admin panel after the business pays. |
| **Objectionable-word filter** | `utils/content_filter.dart`, used for posts and comments | Guideline 1.2 asks for filtering as well as report/block. |
| iOS 15 minimum, iPhone only, Xcode 27 build | `project.pbxproj`, `ios/Podfile`, workflow `runs-on: xcode-27` | Apple's requirements from April 2027 (ITMS-90068 / ITMS-90725). |

---

## 6. Releasing

### iOS (no Mac needed)

Full guide: **[ios-testflight.md](ios-testflight.md)**. In short:

1. Raise the `version:` in `pubspec.yaml` for a new App Store version (for example `1.0.1+20`), commit, and push to `main`.
2. GitHub → **Actions → iOS App Store release → Run workflow**. Leave the inputs blank, or set
   *Build number* to a number higher than every earlier upload.
3. About 20 minutes later the build is in App Store Connect. About 15 minutes after that it shows in **TestFlight**.
4. Test it on an iPhone through TestFlight.
5. App Store Connect → **+ Version** (or the existing version) → select the build → fill in *What's New* →
   **Add for Review → Submit**. The review details (demo login and notes) carry over between versions;
   check that they're still correct.

**Build numbers** are `pubspec build number + workflow run number` unless you enter one, so
they always go up. Version 1.0 (build 22) is on the App Store; build **23** (version 1.0.1) was uploaded on 21 Dec 2026.
The workflow's run number restarted when releases moved to `SuhasGaidhane/LifeStyle`, so enter the build number by hand.

### In-app update prompt

`AppUpdateService` compares the server's latest version row (admin panel → App Versions)
with the build number compiled into the app (`ApiConfig.iosBuildNumber` / `androidBuildNumber`).

- `iosBuildNumber` is still **1** in the 1.0 release (build 18).
- **Before each iOS release, set `ApiConfig.iosBuildNumber` to the build number you'll upload,** and
  enter that same number in the workflow's *Build number* input.
- Add or update the **iOS** row in the admin panel only **after** that version is live. Never do it while a
  version is in review: the reviewer would see "Update Required".
- Set `is_force_update` only when old versions truly can't work.

### Android

There's no CI workflow. Build locally with the keystore in place:
`flutter build appbundle --release`, then upload `build/app/outputs/bundle/release/app-release.aab`
to Play Console. Increase the build number (`+N` in `pubspec.yaml`) each time, and keep
`ApiConfig.androidBuildNumber` in step with it for the update prompt.

---

## 7. Running the service day to day

| Task | How |
|---|---|
| **Handle reports (within 24 hours, Apple requires it)** | Admin panel → Contact messages → subject `Post report: …`. The message has the post ID and the poster's user ID. Delete the post, and delete or ban repeat offenders through Manage Users. |
| Make someone an admin | Set `is_admin = 1` on their user (admin panel → Users, or the database). |
| Change banners, services, locations, pricing | Admin panel sections, or the database. |
| Ask users to update | Admin panel → App Versions (see section 6). |
| Answer users | Admin panel → Contact messages. They come from the in-app Contact Us screen. |
| Renew iOS signing | The certificate and profile expire **21 Dec 2027**. See *Renewing* in [ios-testflight.md](ios-testflight.md). |
| Apple developer membership | Renew every year, or the app is removed from sale. |

---

## 8. App Store history

| Date | Event |
|---|---|
| Oct 2026 and 3 Nov 2026 | Earlier submissions (build 6). Closed without approval. They used demo login `1234567890`/`123456`, which doesn't work on the server. |
| 29 Nov 2026 | Builds 16 and 18 uploaded with the GitHub workflow. **Version 1.0 (build 18) submitted** with the compliance features above. Release setting: *automatically after approval*. |

| 9 Dec 2026 | Build 18 **rejected**: 2.1 crash on launch (iOS 27, no UIScene) and 2.3.3 marketing screenshots. |
| 12 Dec 2026 | **Build 22 submitted**: UIScene fix, no payments/paywall on iOS, word filter, new screenshots, corrected demo login, support/privacy URLs (lifestyle-policies), App Privacy label (11 data types), age-rating update, Mac/Vision Pro off. |
| 21 Dec 2026 | Version 1.0 live. iOS releases moved to `SuhasGaidhane/LifeStyle` with a new distribution certificate and profile. **Build 23 (1.0.1) uploaded**: keyboard closes after the 10-digit number and the 6-digit OTP, fixed the blank grey service list in Add Shop on iOS. |

Earlier rejection messages are in App Store Connect → the app → **App Review** (Resolution Center).

---

## 9. Known issues and technical debt

Ranked by importance:

1. **Server security**: see `PRIVATE-HANDOVER.md`. The API doesn't authenticate requests. This is the top priority after launch.
   Once the server requires a login token, `ApiService` must send it (it sends no auth header today), and the demo
   login and Delete Account must keep working.
2. **Blocking is per phone.** Add `POST /block` on the server and filter blocked users in `GET /posts`. Then call it
   from `PostController.blockUser`.
3. **Reports use the contact form.** A dedicated `post_reports` table and admin screen would make moderation easier.
4. **Some local-only actions:** `PostController.editPost` and `deletePost` change only the phone's copy (marked in the code).
   The notifications screen uses dummy data and is hidden. `lib/app/data/dummy_data.dart` is leftover sample data.
5. **The app icon** is upscaled from the 192 px Android icon. To replace it, put a 1024 × 1024 PNG with no transparency into
   `ios/Runner/Assets.xcassets/AppIcon.appiconset/` at each listed size (or use `flutter_launcher_icons`).
6. **UIScene lifecycle:** Flutter warns that UIScene support will soon be required on iOS. Follow
   <https://flutter.dev/to/uiscene-migration> before a future Xcode makes it mandatory.
7. Many packages are outdated, and the analyzer reports about 200 style warnings. Nothing blocks the build.
8. `analysis_options.yaml` and the `test/` folder are the Flutter defaults; there are no real tests.

---

## 10. Troubleshooting

| Problem | Fix |
|---|---|
| iOS workflow fails | Open the failed step. The build step prints Xcode's real errors under "Xcode errors". The common causes are in [ios-testflight.md](ios-testflight.md#troubleshooting). |
| "Deployment target … 15.0 to 27.x" errors | `ios/Podfile` must keep the `post_install` block that raises pods to 15.0. |
| Apple email "ITMS-…" after upload | It's usually a warning. Fix it in the next build; the build itself was delivered. |
| Users can't log in | Check the WhatsApp OTP provider and the server (`POST /auth/send-otp`). |
| Push notifications stop | Firebase console → Cloud Messaging. The APNs key or certificate must be valid for iOS. |
| Reviewer can't log in | Check that the demo login (`ApiConfig.reviewMobile` / `reviewOtp`) works on a TestFlight build, that the server is up, and that App Store Connect → App Review Information has the same values. |
