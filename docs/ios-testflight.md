# Publishing the iOS app to TestFlight (no Mac needed)

The app is built, signed and uploaded by the GitHub Actions workflow
[`.github/workflows/ios-app-store.yml`](../.github/workflows/ios-app-store.yml),
which runs on a GitHub-hosted Mac. Every upload to App Store Connect appears in
TestFlight automatically.

| | |
|---|---|
| Bundle ID | `com.varia.lifestyle` |
| Apple team ID | `C5RQGRY926` |
| Signing files folder (local, never commit) | `C:\Users\PC i5\ios-signing` (`~/ios-signing` in Git Bash) |
| Distribution certificate expires | 29 Nov 2027 |
| Provisioning profile `LifeStyle App Store` expires | 29 Nov 2027 |

---

## Publishing a new build

1. GitHub → **Actions** → **iOS App Store release** → **Run workflow**.
2. Leave the inputs blank to use the version from `pubspec.yaml`. The build
   number is the pubspec build number plus the run number, so it goes up on
   every run. Untick **Upload** to only test building and signing.
3. The run takes about 15–25 minutes. The signed `.ipa` is also kept as a run
   artifact for 7 days.
4. Apple processes the upload for another 5–30 minutes, then it shows in
   App Store Connect → the app → **TestFlight**.
5. First time only: answer the **export compliance** question, then add testers
   under **Internal Testing**. Testers install with the TestFlight app on iPhone.
   External testers need a one-time Beta App Review.

To release to the App Store, pick the processed build on the version page in
App Store Connect and click **Add for Review**.

---

## One-time setup (already done on 29 Nov 2026)

Run the commands in **Git Bash** from the project folder. The helper script
`scripts/ios_signing.sh` writes everything to `~/ios-signing`.

### 1. App ID

- App Store Connect → Apps → **+** → New App, bundle ID `com.varia.lifestyle`.
- developer.apple.com → Identifiers → `com.varia.lifestyle`: **Push
  Notifications** must be ticked (the app uses Firebase push).

### 2. Distribution certificate

```bash
scripts/ios_signing.sh csr
```

Upload `~/ios-signing/ios_distribution.csr` at
<https://developer.apple.com/account/resources/certificates/add> →
**Apple Distribution** (under *Software*, not the push/APNs certificate) →
download `distribution.cer`.

```bash
scripts/ios_signing.sh p12 ~/Downloads/distribution.cer
```

This checks the certificate was made from your private key and writes
`IOS_DIST_CERT_P12_BASE64.txt` and `IOS_DIST_CERT_PASSWORD.txt`.

> `aps.cer` / "Apple Push Services" is the wrong certificate. The script refuses
> it because it does not match the private key.

### 3. Provisioning profile

<https://developer.apple.com/account/resources/profiles/add> → Distribution →
**App Store Connect** → `com.varia.lifestyle` → tick the distribution
certificate from step 2 → name it `LifeStyle App Store` → download.

```bash
scripts/ios_signing.sh profile ~/Downloads/LifeStyle_App_Store.mobileprovision
```

Writes `IOS_PROVISION_PROFILE_BASE64.txt`.

### 4. App Store Connect API key

<https://appstoreconnect.apple.com/access/integrations/api> → **+** → name
`GitHub Actions`, access **App Manager** → Generate. Note the **Key ID** and the
**Issuer ID**, and download `AuthKey_<KEYID>.p8` (Apple allows this only once).
Copies are kept in `~/ios-signing` as `APPSTORE_API_KEY_ID.txt`,
`APPSTORE_API_ISSUER_ID.txt` and `APPSTORE_API_PRIVATE_KEY.txt`.

### 5. GitHub repository secrets

<https://github.com/vaibhavghugase/LifeStyle/settings/secrets/actions> →
**New repository secret** for each:

| Secret | Value (file in `~/ios-signing`) |
|---|---|
| `IOS_DIST_CERT_P12_BASE64` | `IOS_DIST_CERT_P12_BASE64.txt` |
| `IOS_DIST_CERT_PASSWORD` | `IOS_DIST_CERT_PASSWORD.txt` |
| `IOS_PROVISION_PROFILE_BASE64` | `IOS_PROVISION_PROFILE_BASE64.txt` |
| `APPSTORE_API_KEY_ID` | `APPSTORE_API_KEY_ID.txt` |
| `APPSTORE_API_ISSUER_ID` | `APPSTORE_API_ISSUER_ID.txt` |
| `APPSTORE_API_PRIVATE_KEY` | `APPSTORE_API_PRIVATE_KEY.txt` (whole file, including the `BEGIN`/`END` lines) |

Copy a long value to the clipboard instead of selecting it by hand:

```bash
clip < ~/ios-signing/IOS_PROVISION_PROFILE_BASE64.txt
```

---

## Renewing (before 29 Nov 2027)

When the certificate or profile expires the workflow stops with a clear error.

- **Profile only:** edit or regenerate it on developer.apple.com, download, run
  `scripts/ios_signing.sh profile <file>` and update `IOS_PROVISION_PROFILE_BASE64`.
- **Certificate:** move the old `~/ios-signing` folder aside, repeat steps 2–3,
  and update the three `IOS_*` secrets. The profile must include the new
  certificate.
- The API key does not expire; revoke and recreate it only if it leaks.

## Troubleshooting

| Error in the run | Fix |
|---|---|
| `Repository secret … is not set` | Add that secret (step 5). |
| `No valid Apple Distribution certificate` | Wrong `.p12` or password; redo step 2 and update both secrets. |
| `… is a Development, Ad Hoc or Enterprise profile` | Create an **App Store Connect** profile (step 3). |
| `certificate … is not part of provisioning profile` | Edit the profile, tick the current certificate, download again. |
| `profile has no Push Notifications` (warning) | Enable Push for the App ID, regenerate the profile. |
| Upload rejected: build number already used | Run again (the number increases) or enter a higher build number. |
| Upload: authentication failed | Check the three `APPSTORE_API_*` secrets; the key needs App Manager access. |

## Keep safe

`~/ios-signing` holds the signing private key and the `.p8` API key, which
cannot be downloaded again. Back it up somewhere encrypted (password manager or
encrypted drive), never commit it, and delete the copies of
`AuthKey_*.p8`, `distribution.cer` and `aps.cer` from Downloads.
