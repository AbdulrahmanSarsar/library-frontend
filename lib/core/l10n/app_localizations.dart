import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Library in Your Pocket'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse the library\'s books, borrow what you like and set a return date for each book; we\'ll remind you before the due date.'**
  String get welcomeSubtitle;

  /// No description provided for @createAccountBtn.
  ///
  /// In en, this message translates to:
  /// **'Create an account on your mobile phone'**
  String get createAccountBtn;

  /// No description provided for @haveAccountLoginBtn.
  ///
  /// In en, this message translates to:
  /// **'I\'ve account, LOGIN'**
  String get haveAccountLoginBtn;

  /// No description provided for @termsAgreement.
  ///
  /// In en, this message translates to:
  /// **'By following, You agree to the Terms of Use and Privacy Policy'**
  String get termsAgreement;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @loginError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect mobile number or password, please check and try again'**
  String get loginError;

  /// No description provided for @loginBtn.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginBtn;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerTitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @defaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Default Address'**
  String get defaultAddress;

  /// No description provided for @registerBtn.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerBtn;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get alreadyHaveAccount;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get navCart;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a book, author, or category'**
  String get searchHint;

  /// No description provided for @dueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get dueSoon;

  /// No description provided for @returnPrefix.
  ///
  /// In en, this message translates to:
  /// **'Return:'**
  String get returnPrefix;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @catAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catAll;

  /// No description provided for @catNovels.
  ///
  /// In en, this message translates to:
  /// **'Novels'**
  String get catNovels;

  /// No description provided for @catHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get catHistory;

  /// No description provided for @catPhilosophy.
  ///
  /// In en, this message translates to:
  /// **'Philosophy'**
  String get catPhilosophy;

  /// No description provided for @catScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get catScience;

  /// No description provided for @availableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get availableNow;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @availableCount.
  ///
  /// In en, this message translates to:
  /// **'{count} available'**
  String availableCount(int count);

  /// No description provided for @filterAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get filterAvailable;

  /// No description provided for @filterLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get filterLatest;

  /// No description provided for @filterPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get filterPrice;

  /// No description provided for @publishedYear.
  ///
  /// In en, this message translates to:
  /// **'Published year'**
  String get publishedYear;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @copiesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} copies'**
  String copiesCount(int count);

  /// No description provided for @rentalPrice.
  ///
  /// In en, this message translates to:
  /// **'Rental price'**
  String get rentalPrice;

  /// No description provided for @aboutBook.
  ///
  /// In en, this message translates to:
  /// **'About Book'**
  String get aboutBook;

  /// No description provided for @addToBorrowCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Borrow Cart'**
  String get addToBorrowCart;

  /// No description provided for @addedToBorrowCart.
  ///
  /// In en, this message translates to:
  /// **'Added to Borrow Cart'**
  String get addedToBorrowCart;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @books.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get books;

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String resultsCount(int count);

  /// No description provided for @booksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} books'**
  String booksCount(int count);

  /// No description provided for @borrowCart.
  ///
  /// In en, this message translates to:
  /// **'Borrow Cart'**
  String get borrowCart;

  /// No description provided for @emptyCart.
  ///
  /// In en, this message translates to:
  /// **'Your borrow cart is empty'**
  String get emptyCart;

  /// No description provided for @totalCopies.
  ///
  /// In en, this message translates to:
  /// **'Total copies'**
  String get totalCopies;

  /// No description provided for @earliestReturnDate.
  ///
  /// In en, this message translates to:
  /// **'Earliest return date'**
  String get earliestReturnDate;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get proceedToCheckout;

  /// No description provided for @returnDateForBook.
  ///
  /// In en, this message translates to:
  /// **'Return Date for \"{bookTitle}\"'**
  String returnDateForBook(String bookTitle);

  /// No description provided for @duration1Week.
  ///
  /// In en, this message translates to:
  /// **'1 Week'**
  String get duration1Week;

  /// No description provided for @duration2Weeks.
  ///
  /// In en, this message translates to:
  /// **'2 Weeks'**
  String get duration2Weeks;

  /// No description provided for @duration3Weeks.
  ///
  /// In en, this message translates to:
  /// **'3 Weeks'**
  String get duration3Weeks;

  /// No description provided for @duration1Month.
  ///
  /// In en, this message translates to:
  /// **'1 Month'**
  String get duration1Month;

  /// No description provided for @maxBorrowNote.
  ///
  /// In en, this message translates to:
  /// **'You can select a return date up to 30 days'**
  String get maxBorrowNote;

  /// No description provided for @confirmDate.
  ///
  /// In en, this message translates to:
  /// **'Confirm Date: {date}'**
  String confirmDate(String date);

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @deliveryLocation.
  ///
  /// In en, this message translates to:
  /// **'Delivery Location'**
  String get deliveryLocation;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @detectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Detected from your current location'**
  String get detectedLocation;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery'**
  String get cashOnDelivery;

  /// No description provided for @cashOnDeliverySub.
  ///
  /// In en, this message translates to:
  /// **'Pay when you receive the books'**
  String get cashOnDeliverySub;

  /// No description provided for @bankCard.
  ///
  /// In en, this message translates to:
  /// **'Bank Card'**
  String get bankCard;

  /// No description provided for @bankCardSub.
  ///
  /// In en, this message translates to:
  /// **'We only save the last 4 digits'**
  String get bankCardSub;

  /// No description provided for @cardholderName.
  ///
  /// In en, this message translates to:
  /// **'Cardholder Name'**
  String get cardholderName;

  /// No description provided for @last4Digits.
  ///
  /// In en, this message translates to:
  /// **'Last 4 digits'**
  String get last4Digits;

  /// No description provided for @eWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get eWallet;

  /// No description provided for @eWalletSub.
  ///
  /// In en, this message translates to:
  /// **'Pay using your wallet number'**
  String get eWalletSub;

  /// No description provided for @totalBooksLabel.
  ///
  /// In en, this message translates to:
  /// **'Total ({count} books)'**
  String totalBooksLabel(int count);

  /// No description provided for @confirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order'**
  String get confirmOrder;

  /// No description provided for @orderSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order Sent Successfully'**
  String get orderSentSuccess;

  /// No description provided for @orderSentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your order is now being prepared, and we will send you a notification as soon as it leaves the library.'**
  String get orderSentSubtitle;

  /// No description provided for @trackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track Order'**
  String get trackOrder;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @statusAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statusAll;

  /// No description provided for @statusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get statusPreparing;

  /// No description provided for @statusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get statusSent;

  /// No description provided for @statusShipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get statusShipped;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @noOrdersInCategory.
  ///
  /// In en, this message translates to:
  /// **'No orders in this category'**
  String get noOrdersInCategory;

  /// No description provided for @orderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderStatus;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @orderTimeline.
  ///
  /// In en, this message translates to:
  /// **'Order Timeline'**
  String get orderTimeline;

  /// No description provided for @orderReceived.
  ///
  /// In en, this message translates to:
  /// **'Order Received'**
  String get orderReceived;

  /// No description provided for @awaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Awaiting your confirmation'**
  String get awaitingConfirmation;

  /// No description provided for @booksItemsCount.
  ///
  /// In en, this message translates to:
  /// **'Books - {count} items'**
  String booksItemsCount(int count);

  /// No description provided for @returnBy.
  ///
  /// In en, this message translates to:
  /// **'Return by {date}'**
  String returnBy(String date);

  /// No description provided for @confirmReceipt.
  ///
  /// In en, this message translates to:
  /// **'Confirm Receipt'**
  String get confirmReceipt;

  /// No description provided for @orderReceiptConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order receipt confirmed'**
  String get orderReceiptConfirmed;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @allNotificationsRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read'**
  String get allNotificationsRead;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @activeBorrows.
  ///
  /// In en, this message translates to:
  /// **'Active Borrows'**
  String get activeBorrows;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @savedBooksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} saved books'**
  String savedBooksCount(int count);

  /// No description provided for @noFavoriteBooks.
  ///
  /// In en, this message translates to:
  /// **'No favorite books yet'**
  String get noFavoriteBooks;

  /// No description provided for @borrowArchive.
  ///
  /// In en, this message translates to:
  /// **'Borrow Archive'**
  String get borrowArchive;

  /// No description provided for @borrowedBooksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} borrowed books'**
  String borrowedBooksCount(int count);

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get tabReturned;

  /// No description provided for @tabOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get tabOverdue;

  /// No description provided for @recentlyReturned.
  ///
  /// In en, this message translates to:
  /// **'Recently Returned'**
  String get recentlyReturned;

  /// No description provided for @returned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get returned;

  /// No description provided for @borrowAgain.
  ///
  /// In en, this message translates to:
  /// **'Borrow Again'**
  String get borrowAgain;

  /// No description provided for @late.
  ///
  /// In en, this message translates to:
  /// **'late'**
  String get late;

  /// No description provided for @myStatistics.
  ///
  /// In en, this message translates to:
  /// **'My Statistics'**
  String get myStatistics;

  /// No description provided for @period3Months.
  ///
  /// In en, this message translates to:
  /// **'3 Months'**
  String get period3Months;

  /// No description provided for @period6Months.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get period6Months;

  /// No description provided for @period1Year.
  ///
  /// In en, this message translates to:
  /// **'1 Year'**
  String get period1Year;

  /// No description provided for @booksBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Books Borrowed'**
  String get booksBorrowed;

  /// No description provided for @ordersByStatus.
  ///
  /// In en, this message translates to:
  /// **'Orders by Status'**
  String get ordersByStatus;

  /// No description provided for @favoriteGenre.
  ///
  /// In en, this message translates to:
  /// **'Favorite Genre: {genre}'**
  String favoriteGenre(String genre);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSheetNote.
  ///
  /// In en, this message translates to:
  /// **'Screen direction updates immediately, and notifications follow the same language.'**
  String get languageSheetNote;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get changePhoto;

  /// No description provided for @loginIdCannotChange.
  ///
  /// In en, this message translates to:
  /// **'Login ID, cannot be changed'**
  String get loginIdCannotChange;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @noInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternetTitle;

  /// No description provided for @noInternetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please check your network connection and try again.'**
  String get noInternetSubtitle;

  /// No description provided for @serverErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something Went Wrong'**
  String get serverErrorTitle;

  /// No description provided for @serverErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to load data right now. Please try again.'**
  String get serverErrorSubtitle;

  /// No description provided for @emptyBooksTitle.
  ///
  /// In en, this message translates to:
  /// **'No Books Found'**
  String get emptyBooksTitle;

  /// No description provided for @emptyBooksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'There are no books to display here yet.'**
  String get emptyBooksSubtitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
