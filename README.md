# dMAT Practice (Mobile)

Cross-platform Flutter mobile app (iOS and Android) for preparing for the dMAT Core and Subject Modules. All question generators, verifiers, diagrams, timers, and session history run locally on-device with no sign-up and no user tracking.

## iOS Builds & Distribution (GitHub Actions macOS)

iOS release `.ipa` builds run on official Apple macOS runners via [.github/workflows/build-ios.yml](.github/workflows/build-ios.yml) using real Xcode. No Mac or Linux cross-compiler is needed.

### Option A: Unsigned Release IPA (Free, for Sideloading)

Every push to `main` (or manual run with `distribution: unsigned`) runs `flutter analyze`, `flutter test`, and builds a standalone release `.ipa`:

1. Open your repository on GitHub -> **Actions** -> **Build iOS (IPA)**.
2. Download the `dmat-practice-ios-unsigned` artifact and extract `dmat-practice-ios-unsigned.ipa`.
3. Anyone can install it on an iPhone using **AltStore**, **SideStore**, or **Sideloadly** with a free Apple ID (then trust the profile in **Settings -> General -> VPN & Device Management**).
   - Free Apple ID signatures last 7 days and can be refreshed automatically by AltStore/SideStore.
4. Pushing a version tag (for example `git tag v1.0.0 && git push origin v1.0.0`) automatically attaches the `.ipa` to a GitHub Release so users can download it directly.

### Option B: Public Distribution via TestFlight / App Store (Paid Apple Developer Program)

To let anyone install via a **TestFlight public link** or the **App Store** (no 7-day expiry, no sideloading tools):

1. Enroll in the **Apple Developer Program** (\$99/year).
2. In **App Store Connect**, create an App record with Bundle ID `com.botzaifa.dmatMobile`.
3. Create an **Apple Distribution** certificate (export as `.p12`) and an **App Store** provisioning profile (`.mobileprovision`) for `com.botzaifa.dmatMobile`.
4. Add these GitHub Actions repository secrets (**Settings -> Secrets and variables -> Actions**):
   - `APPLE_TEAM_ID`: Your 10-character Apple Team ID
   - `IOS_CERTIFICATE_BASE64`: `base64 -w0 dist.p12`
   - `IOS_CERTIFICATE_PASSWORD`: Password for `dist.p12`
   - `IOS_PROVISIONING_PROFILE_BASE64`: `base64 -w0 profile.mobileprovision`
   - `APP_STORE_CONNECT_API_KEY_ID`: Key ID from App Store Connect -> Users and Access -> Integrations
   - `APP_STORE_CONNECT_ISSUER_ID`: Issuer ID from the same page
   - `APP_STORE_CONNECT_API_PRIVATE_KEY`: Contents of `AuthKey_<KEY_ID>.p8`
5. Run **Actions -> Build iOS (IPA) -> Run workflow** with:
   - `distribution`: `app-store`
   - `upload_testflight`: `true`
6. In **App Store Connect -> TestFlight**, enable a **Public Link** and share it so other users can install the app directly via Apple's TestFlight app (or submit for App Store review).

## Local Development

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```
