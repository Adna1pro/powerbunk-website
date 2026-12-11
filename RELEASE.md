# Powerbunk – release checklist (Android)

Never commit `env.json`, `android/key.properties`, any `.jks`, or
`google-services.json`. Share them privately. Check that the root
`.gitignore` lists `env.json` and `android/app/google-services.json`.

## 1. One-time setup

1. **env.json** (project root, next to pubspec.yaml). Copy `env.example.json`
   and fill in real values. `OCM_API_KEY` turns on live Open Charge Map
   results for areas outside the stations file.
2. **Firebase console → Authentication → Sign-in method**: Anonymous ON,
   Google ON.
3. **Firestore rules**: Firebase console → Firestore → database `powerbunk`
   → Rules → paste `firestore.rules` → Publish.
   (Or: `firebase deploy --only firestore:rules`.)
4. **Upload key** (once; keep the .jks and passwords safe, losing them
   means you cannot update the app):
   ```
   keytool -genkey -v -keystore ~/powerbunk-upload.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```
   Then create `android/key.properties`:
   ```
   storePassword=…
   keyPassword=…
   keyAlias=upload
   storeFile=/Users/<you>/powerbunk-upload.jks
   ```
5. **SHA-1 fingerprints.** Release builds are signed with a different key,
   so Google Sign-In and the Maps/Places/Routes key need its SHA-1 too:
   ```
   keytool -list -v -keystore ~/powerbunk-upload.jks -alias upload
   ```
   - Firebase console → Project settings → Android app → Add fingerprint
     (upload key SHA-1). After the first Play upload, also add the
     **App signing key** SHA-1 from Play Console → Setup → App signing.
     Download the new `google-services.json` into `android/app/`.
   - Google Cloud console → Credentials → your Maps key → Android apps:
     add `com.powerbunk.app` with both SHA-1s.
   - In `env.json`, set `ANDROID_SHA1` to the SHA-1 of the build you run.

## 2. Each release

1. Bump `version:` in pubspec.yaml (e.g. `1.0.0+1` → `1.0.1+2`; the number
   after `+` must go up on every upload).
2. Build:
   ```
   flutter clean && flutter pub get
   flutter build appbundle --release --dart-define-from-file=env.json
   ```
   Output: `build/app/outputs/bundle/release/app-release.aab`.
   For a test APK to share directly:
   `flutter build apk --release --dart-define-from-file=env.json`.
3. Play Console → Testing → **Internal testing** → Create release → upload
   the .aab → add testers (emails) → Save → Review → Roll out.
4. Personal developer accounts made after 13 Nov 2023 must run a **closed
   test with at least 12 testers for 14 days** before Production access.
   Start it as early as possible.

## 3. Test recipe (two phones)

Hosting needs the team's approval, done in the Firebase console:

1. Phone A (host): Profile → Become a host → phone code → list a charger →
   Add details (Phase 2) → Submit.
2. Console → Firestore → `users/{A uid}/chargers/{id}` → set
   `status` = `approved`. Phone A shows "Your charger is live" and the
   charger appears on everyone's map with a **Powerbunk** label.
3. Phone B (driver): tap the charger → Request to charge → Send.
4. Phone A gets a popup → Accept. Phone B sees "Host accepted", can call
   and get directions. Phone A: Charging done → amount → it shows in
   "This month".

## Known limits (v1)

- OTP is a demo (code 123456). Real SMS before a public launch.
- Requests reach the host only while the host's app is open (no push yet).
- Payments are off: drivers pay hosts at the charger.
- iOS is not configured yet.
