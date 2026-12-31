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

## جلسة تسجيل الدخول

بعد تسجيل الدخول أو إنشاء الحساب يُحفظ توكن الجلسة فقط في التخزين الآمن
للنظام (Android Keystore / iOS Keychain)، وليس كلمة المرور. عند بدء التطبيق
يُقرأ التوكن ويُتحقق منه عبر `/auth/me` قبل فتح الواجهة الأصلية.
انقطاع الإنترنت لا يمسح الجلسة؛ تظهر إمكانية إعادة المحاولة.
انتهاء الجلسة (HTTP 401) يمسح التوكن ويعيد المستخدم إلى شاشة الترحيب.
تسجيل الخروج يحاول إلغاء التوكن على السيرفر ثم يمسحه من الجهاز حتى في حال
انقطاع الاتصال؛ إلغاء التوكن على السيرفر يتطلب اتصالاً به.

اختبار على الموبايل: سجّل الدخول مرة واحدة، أغلق التطبيق من التطبيقات
الحديثة وافتحه مجدداً، ثم سجّل الخروج وأعد فتحه. يجب أن تظهر شاشة الترحيب
فقط بعد تسجيل الخروج أو انتهاء صلاحية الجلسة.

### Android Firebase push notifications

The Android client uses the registered Android app's non-secret Firebase
configuration at `android/app/google-services.json`. Push is initialized only
on Android, registers a real device token with the authenticated backend after
permission is granted, and retries on app resume or token rotation. A tap opens
the signed-in reader's inbox; messages received in the foreground refresh it.
The backend must have a service-account JSON from the same Firebase project
configured through `FIREBASE_CREDENTIALS` on the server, outside the public
directory. Never commit a service-account private key. iOS messaging requires a separate Firebase iOS registration and APNs setup;
in-app database notifications continue working on both platforms. For iOS,
register bundle ID `tech.abdulrahmansarsar.library` in the SAME Firebase project,
install the matching `GoogleService-Info.plist` as a Runner target resource,
enable Xcode Push Notifications + Background Modes (remote notifications),
upload a permitted APNs authentication key in Firebase project settings, and
reissue a matching provisioning profile. Only then build with
`--dart-define=IOS_FIREBASE_ENABLED=true` and test on a physical device. No
Android config is reused for iOS and no APNs secret belongs in Git.
