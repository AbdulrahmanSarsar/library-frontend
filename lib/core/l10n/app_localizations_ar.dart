// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get welcomeTitle => 'مكتبتك في جيبك';

  @override
  String get welcomeSubtitle =>
      'تصفح كتب المكتبة، استعر ما يعجبك وحدد تاريخ الإرجاع لكل كتاب؛ سنذكرك قبل موعد الاستحقاق.';

  @override
  String get createAccountBtn => 'إنشاء حساب برقم هاتفك المحمول';

  @override
  String get haveAccountLoginBtn => 'لدي حساب، تسجيل الدخول';

  @override
  String get termsAgreement =>
      'بالمتابعة، فإنك توافق على شروط الاستخدام وسياسة الخصوصية';

  @override
  String get welcomeBack => 'أهلاً بعودتك';

  @override
  String get mobileNumber => 'رقم الموبايل';

  @override
  String get password => 'كلمة المرور';

  @override
  String get loginError =>
      'الرقم أو كلمة المرور غير صحيحة، تأكد منهما وحاول مجدداً';

  @override
  String get loginBtn => 'تسجيل الدخول';
}
