# Release
- Play Store bundle: `flutter build appbundle --release --obfuscate --split-debug-info=symbols/<version>`
- iOS: `flutter build ios --release`
- Keep each `symbols/<version>` folder somewhere safe. Without it, crash reports cannot be read. It is not committed.
- Icons and launch images: `python3 tool/art/build_icon.py`

## Needed from the owner before a store upload
1. **Android signing**: create an upload key once, back it up, and never commit it.
   ```
   keytool -genkeypair -v -keystore android/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   Then create `android/key.properties` (paths are relative to `android/`):
   ```
   storeFile=upload-keystore.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```
   Without this file, release builds are left unsigned and Play will reject them. Check a finished bundle with
   `keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab`.
2. **iOS signing**: choose a development team in Xcode.
3. **App ids**: `com.the_lazy_bear_club.grocery_store_kids_game` (Android) and `com.thelazybearclub.groceryStoreKidsGame` (iOS). Confirm them before uploading; they cannot be changed after the first upload.
4. Store listing, age rating and the children's-app declarations. The game collects nothing and has no network features.
5. A public privacy policy page (the text in the app can be reused).

## Updating
Raise `version` in `pubspec.yaml` and `AppConfig.version`. If the save format changes, raise `saveVersion` and add a migration in `lib/data/save_repository.dart`; never clear progress.
