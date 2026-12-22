# Android AAB build fallback (local signing)

Use the manual `Android bundle for local signing` action on main if the local Gradle build cannot complete. It runs tests, creates a temporary CI-only key, builds an AAB, strips just its top-level signature files, verifies every remaining ZIP entry by SHA-256, checks that Jarsigner reports unsigned, validates with Google's pinned Bundletool, and publishes an unsigned AAB artifact plus checksum for 7 days. The user's real keystore is **never** uploaded to GitHub and no signing secret is configured. The workflow cannot publish to Google Play.

1. Download the unsigned bundle artifact for the intended commit. Extract it. Verify SHA256SUMS.txt against the .aab.
2. On your trusted computer, sign the unsigned AAB with the real upload key:

   ```powershell
   jarsigner -keystore 'C:\path\to\your-upload-key.jks' -signedjar app-release.aab app-release-unsigned.aab your-upload-alias
   jarsigner -verify -verbose -certs app-release.aab
   ```

   Jarsigner prompts for the keystore password; do not place the password in the command history. Inspect the signing certificate fingerprint against the intended upload certificate. Never upload the unsigned artifact directly to Play.
3. Upload only the signed app-release.aab to the **Internal testing** track in Play Console. No public release is created automatically.

References: https://developer.android.com/build/building-cmdline and https://developer.android.com/tools/bundletool.
