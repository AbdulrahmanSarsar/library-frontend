# Library App — الفرونت (Flutter)

هاد تطبيق المستعير (Android و iOS) لمشروع استعارة الكتب.

- **توثيق الـ API (بالعربي):** https://library.almanarsoft.com/docs/ ، والمسارات كلها جاهزة بـ [`lib/core/network/endpoints.dart`](lib/core/network/endpoints.dart).
- **كيف نشتغل سوا:** [`CONTRIBUTING.md`](CONTRIBUTING.md)

## التشغيل

كل الفريق لازم يستخدم **Flutter 3.47.9**، وهي نفس النسخة اللي بيستخدمها الـ CI. تأكّد منها بـ `flutter --version`.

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
