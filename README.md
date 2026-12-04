# Library App — الفرونت (Flutter)

هاد تطبيق المستعير (Android و iOS) لمشروع استعارة الكتب.

- **توثيق الـ API (بالعربي):** https://library.almanarsoft.com/docs/ ، والمسارات كلها جاهزة بـ [`lib/core/network/endpoints.dart`](lib/core/network/endpoints.dart).
- **كيف نشتغل سوا:** [`CONTRIBUTING.md`](CONTRIBUTING.md)

## التشغيل

```bash
flutter pub get
# على المحاكي مع الباك المحلي (php artisan serve)
flutter run
# على موبايل حقيقي أو مع السيرفر
flutter run --dart-define=API_BASE_URL=https://library.almanarsoft.com/api/v1
```

## الـ CI
- كل PR بيمرّ على `dart format` و`flutter analyze` و`flutter test`.
- كل دمج على `main` بيبني APK. بتلاقوه بـ **Actions ← آخر تشغيل ← Artifacts**.
