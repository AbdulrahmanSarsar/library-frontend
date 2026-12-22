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

## اختيار موقع التسليم

من شاشة الدفع اضغط «تغيير» أو أيقونة الخريطة، حرّك الخريطة وحدد النقطة،
وراجع العنوان المقترح قبل الحفظ. تبقى حقول الطلب المرسلة للباكند نفسها:
`address_text`, `latitude`, `longitude`. لا يتطلب التطبيق صلاحية موقع الجهاز،
ولا يتواصل مع خدمة تحديد العنوان إلا بعد اختيار نقطة على الخريطة.
يُستعمل مُحدِّد العناوين الموجود في نظام Android/iOS؛ إذا لم تتوفر تغطية
في المنطقة أو لم يرجع عنواناً، يكتب المستخدم العنوان بنفسه مع الاحتفاظ
بالإحداثيات المحددة من الخريطة.

خريطة المشروع الجامعي تستخدم مربعات OpenStreetMap مع تعريف التطبيق والتخزين
المؤقت حسب ترويسات HTTP، وإظهار الإسناد بجانب الخريطة. قبل أي استخدام واسع
يجب اختيار مزود خرائط مناسب وفق
[OpenStreetMap Tile Usage Policy](https://operations.osmfoundation.org/policies/tiles/).
يمكن تغيير مصدر المربعات والإسناد الموافق له عند البناء باستخدام
`LIBRARY_MAP_TILE_URL` و`LIBRARY_MAP_ATTRIBUTION` عبر `--dart-define`.
بيانات الخريطة: © OpenStreetMap contributors، رخصة ODbL،
[المصدر والرخصة](https://www.openstreetmap.org/copyright).
