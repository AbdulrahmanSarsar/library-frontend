# Library artwork

The three source PNGs are original AI-generated artwork for the university library application.
The book cover contact sheet depicts the six currently seeded catalog titles, rather than claiming actual published book covers. Flutter uses the matching bundled JPG only when both API ID and title match, and prefers any actual cover URL the backend provides.

The native Android and iOS app icon and startup symbol use the open-book artwork. The Flutter welcome page displays the reading photograph at its existing location. The 512px Play Store icon is `play-store-icon.png`; iOS uses its existing 1024px AppIcon asset.

## Android distribution signing

The release AAB must be signed with an upload key. Store the keystore in a secure location, never in Git, and set `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` in the build environment, or use ignored `android/key.properties` with the corresponding `storeFile`, `storePassword`, `keyAlias`, `keyPassword` fields. Use an absolute storeFile path or a path relative to the android directory. A missing upload key is allowed for existing local debug-signed test APKs only; building the release app bundle fails without credentials.

```sh
flutter build appbundle --release
```

iOS bundle ID: `tech.abdulrahmansarsar.library`. The registered developer team must supply its Apple signing certificate/provisioning profile via the chosen macOS build service.
