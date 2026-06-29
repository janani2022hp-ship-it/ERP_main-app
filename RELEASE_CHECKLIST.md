# Release Checklist for Android APK Distribution

## 1) Build type
- Share only release APKs for external testing.
- Use debug APKs only for local development.

## 2) App identity
- Use the product app name, launcher icon, and splash screen.
- Do not distribute builds that still show default Flutter or Android assets.

## 3) Versioning
- Increase the app version and build number for every release.
- Keep UAT and Production versioning separate and traceable.
- Naming convention:
  - `ProductName_VX.Y.Z_BuildN.apk`
  - Example: `PinesphereERP_V1.0.1_Build2.apk`

## 4) APK size
- Keep the APK under 200 MB for Google Play guidelines.
- Prefer AAB for Play Store submission.
- Include the final APK size in the release email.

## 5) Device verification
- Install the APK on a real device with Wi-Fi/Mobile Data OFF.
- Confirm the app installs successfully.
- Re-enable internet and verify the basic flow:
  - login
  - dashboard load
  - one critical screen/action

## 6) Release email contents
- APK file name
- APK size
- version/build details
- target environment (UAT/Prod)
- test credentials
- screenshots of successful install and first launch

## 7) Release integrity
- Ensure no developer bypasses, auto-login seeds, or temporary test config remain in the release build.
- Remove any hardcoded demo credentials from the production flow.
