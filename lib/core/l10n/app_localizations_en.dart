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

  @override
  String get registerTitle => 'Create Account';

  @override
  String get fullName => 'Full Name';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get defaultAddress => 'Default Address';

  @override
  String get registerBtn => 'Create Account';

  @override
  String get alreadyHaveAccount => 'Already have an account? Login';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navCart => 'Cart';

  @override
  String get navOrders => 'Orders';

  @override
  String get navProfile => 'Profile';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get searchHint => 'Search for a book, author, or category';

  @override
  String get dueSoon => 'Due soon';

  @override
  String get returnPrefix => 'Return:';

  @override
  String get days => 'days';

  @override
  String get categories => 'Categories';

  @override
  String get catAll => 'All';

  @override
  String get catNovels => 'Novels';

  @override
  String get catHistory => 'History';

  @override
  String get catPhilosophy => 'Philosophy';

  @override
  String get catScience => 'Science';

  @override
  String get availableNow => 'Available now';

  @override
  String get seeAll => 'See all';

  @override
  String availableCount(int count) {
    return '$count available';
  }

  @override
  String get filterAvailable => 'Available';

  @override
  String get filterLatest => 'Latest';

  @override
  String get filterPrice => 'Price';

  @override
  String get publishedYear => 'Published year';

  @override
  String get available => 'Available';

  @override
  String copiesCount(int count) {
    return '$count copies';
  }

  @override
  String get rentalPrice => 'Rental price';

  @override
  String get aboutBook => 'About Book';

  @override
  String get addToBorrowCart => 'Add to Borrow Cart';

  @override
  String get addedToBorrowCart => 'Added to Borrow Cart';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get books => 'Books';

  @override
  String resultsCount(int count) {
    return '$count results';
  }

  @override
  String booksCount(int count) {
    return '$count books';
  }

  @override
  String get borrowCart => 'Borrow Cart';

  @override
  String get emptyCart => 'Your borrow cart is empty';

  @override
  String get totalCopies => 'Total copies';

  @override
  String get earliestReturnDate => 'Earliest return date';

  @override
  String get total => 'Total';

  @override
  String get proceedToCheckout => 'Proceed to Checkout';

  @override
  String returnDateForBook(String bookTitle) {
    return 'Return Date for \"$bookTitle\"';
  }

  @override
  String get duration1Week => '1 Week';

  @override
  String get duration2Weeks => '2 Weeks';

  @override
  String get duration3Weeks => '3 Weeks';

  @override
  String get duration1Month => '1 Month';

  @override
  String get maxBorrowNote => 'You can select a return date up to 30 days';

  @override
  String confirmDate(String date) {
    return 'Confirm Date: $date';
  }

  @override
  String get checkout => 'Checkout';

  @override
  String get deliveryLocation => 'Delivery Location';

  @override
  String get change => 'Change';

  @override
  String get detectedLocation => 'Detected from your current location';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get cashOnDelivery => 'Cash on Delivery';

  @override
  String get cashOnDeliverySub => 'Pay when you receive the books';

  @override
  String get bankCard => 'Bank Card';

  @override
  String get bankCardSub => 'We only save the last 4 digits';

  @override
  String get cardholderName => 'Cardholder Name';

  @override
  String get last4Digits => 'Last 4 digits';

  @override
  String get eWallet => 'E-Wallet';

  @override
  String get eWalletSub => 'Pay using your wallet number';

  @override
  String totalBooksLabel(int count) {
    return 'Total ($count books)';
  }

  @override
  String get confirmOrder => 'Confirm Order';

  @override
  String get orderSentSuccess => 'Order Sent Successfully';

  @override
  String get orderSentSubtitle =>
      'Your order is now being prepared, and we will send you a notification as soon as it leaves the library.';

  @override
  String get trackOrder => 'Track Order';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get myOrders => 'My Orders';

  @override
  String get statusAll => 'All';

  @override
  String get statusPreparing => 'Preparing';

  @override
  String get statusSent => 'Sent';

  @override
  String get statusShipped => 'Shipped';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get noOrdersInCategory => 'No orders in this category';

  @override
  String get orderStatus => 'Order Status';

  @override
  String get payment => 'Payment';

  @override
  String get unpaid => 'Unpaid';

  @override
  String get orderTimeline => 'Order Timeline';

  @override
  String get orderReceived => 'Order Received';

  @override
  String get awaitingConfirmation => 'Awaiting your confirmation';

  @override
  String booksItemsCount(int count) {
    return 'Books - $count items';
  }

  @override
  String returnBy(String date) {
    return 'Return by $date';
  }

  @override
  String get confirmReceipt => 'Confirm Receipt';

  @override
  String get orderReceiptConfirmed => 'Order receipt confirmed';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get allNotificationsRead => 'All notifications marked as read';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get profile => 'Profile';

  @override
  String get activeBorrows => 'Active Borrows';

  @override
  String get orders => 'Orders';

  @override
  String get favorites => 'Favorites';

  @override
  String savedBooksCount(int count) {
    return '$count saved books';
  }

  @override
  String get noFavoriteBooks => 'No favorite books yet';

  @override
  String get borrowArchive => 'Borrow Archive';

  @override
  String borrowedBooksCount(int count) {
    return '$count borrowed books';
  }

  @override
  String get tabActive => 'Active';

  @override
  String get tabReturned => 'Returned';

  @override
  String get tabOverdue => 'Overdue';

  @override
  String get recentlyReturned => 'Recently Returned';

  @override
  String get returned => 'Returned';

  @override
  String get borrowAgain => 'Borrow Again';

  @override
  String get late => 'late';

  @override
  String get myStatistics => 'My Statistics';

  @override
  String get period3Months => '3 Months';

  @override
  String get period6Months => '6 Months';

  @override
  String get period1Year => '1 Year';

  @override
  String get booksBorrowed => 'Books Borrowed';

  @override
  String get ordersByStatus => 'Orders by Status';

  @override
  String favoriteGenre(String genre) {
    return 'Favorite Genre: $genre';
  }

  @override
  String get language => 'Language';

  @override
  String get languageSheetNote =>
      'Screen direction updates immediately, and notifications follow the same language.';

  @override
  String get done => 'Done';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get changePhoto => 'Change Photo';

  @override
  String get loginIdCannotChange => 'Login ID, cannot be changed';

  @override
  String get changePassword => 'Change Password';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get logOut => 'Log Out';

  @override
  String get noInternetTitle => 'No Internet Connection';

  @override
  String get noInternetSubtitle =>
      'Please check your network connection and try again.';

  @override
  String get serverErrorTitle => 'Something Went Wrong';

  @override
  String get serverErrorSubtitle =>
      'Unable to load data right now. Please try again.';

  @override
  String get emptyBooksTitle => 'No Books Found';

  @override
  String get emptyBooksSubtitle => 'There are no books to display here yet.';

  @override
  String get retry => 'Retry';
}
