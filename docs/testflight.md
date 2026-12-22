# TestFlight distribution (university project)

The **iOS TestFlight Upload** workflow is manual-only, on the original repository's main branch. Its default only compiles an unsigned iOS release. No certificates or keys are needed for that check. The standard macos-26 runner includes Xcode 26.6 and iOS 26.5 SDK at the time of writing, matching the current Apple Xcode 26/iOS 26 SDK minimum. The app's minimum deployment target remains iOS 15. The SDK floor changes to iOS 27 in April 2027; switch to the standard xcode-27 runner and retest before then.

For the protected signed upload job, create a GitHub Actions environment called `testflight-internal`. Restrict deployment branches to main, configure required review if available, disallow admin bypass where possible, and protect main against unreviewed workflow changes. Put the following secrets in that environment, never in the source tree or logs:

| Secret | Value |
| --- | --- |
| IOS_DIST_P12_BASE64 | Base64 of an Apple Distribution certificate exported as a .p12 including its private key. |
| IOS_DIST_P12_PASSWORD | Password for that .p12. |
| IOS_PROFILE_BASE64 | Base64 of the App Store Connect distribution .mobileprovision matching the distribution certificate, team WZ645SD398 and bundle tech.abdulrahmansarsar.library. |
| ASC_API_PRIVATE_KEY | Raw text of the .p8 App Store Connect team API private key. |
| ASC_API_KEY_ID | Key ID of that API key. |
| ASC_API_ISSUER_ID | Issuer ID of the team API key. |

Use an appropriately scoped temporary API key with permission to upload builds. Revoke it/remove secrets when they are no longer needed. Keep the distribution certificate private key in authorized secure custody. The signed job never uploads the IPA as a public GitHub artifact. It validates and uploads only to App Store Connect, then deletes runner signing material.

Manually dispatch from main with `upload_testflight=true` and a unique positive `build_number` (first expected build is 2). Confirm the upload in App Store Connect's TestFlight build processing screen. After processing, assign the build only to the intended private tester group. Existing App Store Connect team users can be internal testers; invited non-team members may require external TestFlight Beta App Review. The workflow does not create a public TestFlight link, submit the build for public App Store review, approve agreements, or release to customers.

References:
- https://docs.flutter.dev/deployment/ios
- https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/sign-xcode-applications
- https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds
