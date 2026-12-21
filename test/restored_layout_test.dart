import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/widgets/premium_button.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/basket/data/library_cart.dart';
import 'package:library_app/features/basket/ui/basket_screen.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';
import 'package:library_app/features/checkout/ui/checkout_screen.dart';

void main() {
  testWidgets(
    'original cart cards display real items and open original checkout',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final cart = LibraryCart.shared;
      addTearDown(cart.clear);
      const realBook = LibraryBook(
        id: 18,
        title: 'A real catalog title for this checkout',
        author: 'Catalog author',
        description: '',
        price: 1250,
        quantity: 2,
        coverUrl: null,
      );
      expect(cart.add(realBook), isTrue);

      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CartScreen(),
        ),
      );
      expect(find.text(realBook.title), findsOneWidget);
      expect(find.byType(PremiumCard), findsWidgets);
      expect(tester.takeException(), isNull);

      final checkout = find.byType(PremiumButton);
      await tester.ensureVisible(checkout);
      await tester.tap(checkout);
      await tester.pumpAndSettle();
      expect(find.byType(CheckoutScreen), findsOneWidget);
      expect(find.byType(PremiumCard), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}
