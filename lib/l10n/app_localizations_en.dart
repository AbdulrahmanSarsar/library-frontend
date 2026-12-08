// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get loginTitle => 'Login';

  @override
  String get welcomeTitle => 'Your Library in Your Pocket';

  @override
  String get welcomeSubtitle =>
      'Browse the library\'s books, borrow what you like and set a return date for each book; we\'ll remind you before the due date.';

  @override
  String get createAccountBtn => 'Create an account on your mobile phone';

  @override
  String get haveAccountLoginBtn => 'I\'ve account, LOGIN';

  @override
  String get termsAgreement =>
      'By following, You agree to the Terms of Use and Privacy Policy';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get mobileNumber => 'Mobile Number';

  @override
  String get password => 'Password';

  @override
  String get loginError =>
      'Incorrect mobile number or password, please check and try again';

  @override
  String get loginBtn => 'Login';
}
