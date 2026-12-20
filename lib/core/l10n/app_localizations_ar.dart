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

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get defaultAddress => 'العنوان الافتراضي';

  @override
  String get registerBtn => 'إنشاء الحساب';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSearch => 'البحث';

  @override
  String get navCart => 'السلة';

  @override
  String get navOrders => 'طلباتي';

  @override
  String get navProfile => 'حسابي';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String get searchHint => 'ابحث عن كتاب، مؤلف، أو تصنيف';

  @override
  String get dueSoon => 'موعد الإرجاع قريب';

  @override
  String get returnPrefix => 'الإرجاع:';

  @override
  String get days => 'أيام';

  @override
  String get categories => 'التصنيفات';

  @override
  String get catAll => 'الكل';

  @override
  String get catNovels => 'روايات';

  @override
  String get catHistory => 'تاريخ';

  @override
  String get catPhilosophy => 'فلسفة';

  @override
  String get catScience => 'علوم';

  @override
  String get availableNow => 'متاح الآن';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String availableCount(int count) {
    return 'متاح $count';
  }

  @override
  String get filterAvailable => 'المتاح';

  @override
  String get filterLatest => 'الأحدث';

  @override
  String get filterPrice => 'السعر';

  @override
  String get publishedYear => 'سنة النشر';

  @override
  String get available => 'التوفر';

  @override
  String copiesCount(int count) {
    return '$count نسخ';
  }

  @override
  String get rentalPrice => 'سعر الاستعارة';

  @override
  String get aboutBook => 'نبذة عن الكتاب';

  @override
  String get addToBorrowCart => 'إضافة إلى سلة الاستعارة';

  @override
  String get addedToBorrowCart => 'تمت الإضافة إلى سلة الاستعارة';

  @override
  String get recentSearches => 'عمليات البحث الأخيرة';

  @override
  String get books => 'الكتب';

  @override
  String resultsCount(int count) {
    return '$count نتائج';
  }

  @override
  String booksCount(int count) {
    return '$count كتب';
  }

  @override
  String get borrowCart => 'سلة الاستعارة';

  @override
  String get emptyCart => 'سلة الاستعارة فارغة حالياً';

  @override
  String get totalCopies => 'إجمالي النسخ';

  @override
  String get earliestReturnDate => 'أقرب موعد إرجاع';

  @override
  String get total => 'المجموع';

  @override
  String get proceedToCheckout => 'متابعة لإتمام الطلب';

  @override
  String returnDateForBook(String bookTitle) {
    return 'موعد إرجاع \"$bookTitle\"';
  }

  @override
  String get duration1Week => 'أسبوع';

  @override
  String get duration2Weeks => 'أسبوعان';

  @override
  String get duration3Weeks => '3 أسابيع';

  @override
  String get duration1Month => 'شهر';

  @override
  String get maxBorrowNote => 'يمكنك اختيار موعد إرجاع حتى 30 يوماً كحد أقصى';

  @override
  String confirmDate(String date) {
    return 'تأكيد الموعد: $date';
  }

  @override
  String get checkout => 'إتمام الطلب';

  @override
  String get deliveryLocation => 'موقع التوصيل';

  @override
  String get change => 'تغيير';

  @override
  String get detectedLocation => 'تم تحديده من موقعك الحالي';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get cashOnDelivery => 'الدفع نقداً عند التسليم';

  @override
  String get cashOnDeliverySub => 'ادفع عند استلام الكتب';

  @override
  String get bankCard => 'بطاقة مصرفية';

  @override
  String get bankCardSub => 'نحفظ آخر 4 أرقام فقط';

  @override
  String get cardholderName => 'اسم حامل البطاقة';

  @override
  String get last4Digits => 'آخر 4 أرقام';

  @override
  String get eWallet => 'محفظة إلكترونية';

  @override
  String get eWalletSub => 'ادفع باستخدام رقم محفظتك';

  @override
  String totalBooksLabel(int count) {
    return 'المجموع ($count كتب)';
  }

  @override
  String get confirmOrder => 'تأكيد الطلب';

  @override
  String get orderSentSuccess => 'تم إرسال الطلب بنجاح';

  @override
  String get orderSentSubtitle =>
      'طلبك قيد التجهيز الآن، وسنرسل لك إشعاراً فور خروجه من المكتبة.';

  @override
  String get trackOrder => 'تتبع الطلب';

  @override
  String get backToHome => 'العودة للرئيسية';

  @override
  String get myOrders => 'طلباتي';

  @override
  String get statusAll => 'الكل';

  @override
  String get statusPreparing => 'قيد التجهيز';

  @override
  String get statusSent => 'تم الإرسال';

  @override
  String get statusShipped => 'في الطريق';

  @override
  String get statusDelivered => 'تم التسليم';

  @override
  String get noOrdersInCategory => 'لا توجد طلبات في هذا التصنيف';

  @override
  String get orderStatus => 'حالة الطلب';

  @override
  String get payment => 'الدفع';

  @override
  String get unpaid => 'غير مدفوع';

  @override
  String get orderTimeline => 'مراحل الطلب';

  @override
  String get orderReceived => 'تم استلام الطلب';

  @override
  String get awaitingConfirmation => 'بانتظار تأكيدك للاستلام';

  @override
  String booksItemsCount(int count) {
    return 'الكتب - $count عناصر';
  }

  @override
  String returnBy(String date) {
    return 'الإرجاع قبل $date';
  }

  @override
  String get confirmReceipt => 'تأكيد الاستلام';

  @override
  String get orderReceiptConfirmed => 'تم تأكيد استلام الطلب';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get allNotificationsRead => 'تم تحديد جميع الإشعارات كمقروءة';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get profile => 'حسابي';

  @override
  String get activeBorrows => 'استعارات نشطة';

  @override
  String get orders => 'الطلبات';

  @override
  String get favorites => 'المفضلة';

  @override
  String savedBooksCount(int count) {
    return '$count كتب محفوظة';
  }

  @override
  String get noFavoriteBooks => 'لا توجد كتب في المفضلة بعد';

  @override
  String get borrowArchive => 'أرشيف الاستعارات';

  @override
  String borrowedBooksCount(int count) {
    return '$count كتاب مستعار';
  }

  @override
  String get tabActive => 'النشطة';

  @override
  String get tabReturned => 'المُرجعة';

  @override
  String get tabOverdue => 'المتأخرة';

  @override
  String get recentlyReturned => 'أُرجعت مؤخراً';

  @override
  String get returned => 'تم الإرجاع';

  @override
  String get borrowAgain => 'استعارة مجدداً';

  @override
  String get late => 'متأخر';

  @override
  String get myStatistics => 'إحصائياتي';

  @override
  String get period3Months => '3 أشهر';

  @override
  String get period6Months => '6 أشهر';

  @override
  String get period1Year => 'سنة';

  @override
  String get booksBorrowed => 'الكتب المستعارة';

  @override
  String get ordersByStatus => 'الطلبات حسب الحالة';

  @override
  String favoriteGenre(String genre) {
    return 'التصنيف المفضل: $genre';
  }

  @override
  String get language => 'اللغة';

  @override
  String get languageSheetNote =>
      'يتغير اتجاه الشاشة فوراً، وتصلك الإشعارات بنفس اللغة المختارة.';

  @override
  String get done => 'تم';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get loginIdCannotChange => 'معرّف تسجيل الدخول، لا يمكن تغييره';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get noInternetTitle => 'لا يوجد اتصال بالإنترنت';

  @override
  String get noInternetSubtitle => 'تحقق من اتصالك بالشبكة ثم أعد المحاولة.';

  @override
  String get serverErrorTitle => 'تعذر تحميل البيانات';

  @override
  String get serverErrorSubtitle =>
      'حدث خطأ أثناء الاتصال بالخادم. يرجى المحاولة لاحقاً.';

  @override
  String get emptyBooksTitle => 'لا توجد كتب';

  @override
  String get emptyBooksSubtitle => 'لم يتم إضافة كتب في هذا القسم بعد.';

  @override
  String get retry => 'إعادة المحاولة';
}
