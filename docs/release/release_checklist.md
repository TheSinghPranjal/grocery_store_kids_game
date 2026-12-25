# Release
- `flutter build apk --release`, `flutter build appbundle --release`, `flutter build ios --release`
- Icons and launch images: `python3 tool/art/build_icon.py`

## Needed from the owner before a store upload
1. **Android signing**: release builds read `android/key.properties` (`storePassword`, `keyPassword`, `keyAlias`, `storeFile`). Create an upload keystore and keep `key.properties` and `*.jks` out of git.
2. **iOS signing**: choose a development team in Xcode.
3. **App ids**: `com.the_lazy_bear_club.grocery_store_kids_game` (Android) and `com.thelazybearclub.groceryStoreKidsGame` (iOS). Confirm them before uploading; they cannot be changed after the first upload.
4. Store listing, age rating and the children's-app declarations. The game collects nothing and has no network features.
5. A public privacy policy page (the text in the app can be reused).

## Updating
Raise `version` in `pubspec.yaml` and `AppConfig.version`. If the save format changes, raise `saveVersion` and add a migration in `lib/data/save_repository.dart`; never clear progress.
