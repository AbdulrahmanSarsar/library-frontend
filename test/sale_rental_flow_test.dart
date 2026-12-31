import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/core/network/transaction_type.dart';
import 'package:library_app/features/basket/data/library_cart.dart';
import 'package:library_app/features/basket/ui/basket_screen.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';
import 'package:library_app/features/catalog/ui/book_details_screen.dart';
import 'package:library_app/features/checkout/ui/checkout_screen.dart';
import 'package:library_app/features/checkout/ui/order_success_screen.dart';
import 'package:library_app/features/orders/data/orders_api.dart';
import 'package:library_app/features/orders/ui/order_details.dart';
import 'package:library_app/features/profile/data/reader_library.dart';

const rent = LibraryBook(
  id: 1,
  title: 'Rental book',
  author: 'Author',
  description: '',
  price: 20,
  quantity: 5,
  coverUrl: null,
);
const sale = LibraryBook(
  id: 2,
  title: 'Purchase book',
  author: 'Author',
  description: '',
  price: 50,
  quantity: 5,
  coverUrl: null,
  transactionType: TransactionType.sale,
);

http.Response reply(int status, Object? data) => http.Response.bytes(
  utf8.encode(jsonEncode({'success': status < 300, 'data': data})),
  status,
);

Widget app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Map<String, dynamic> historicalItem({
  required String title,
  required int qty,
  String? type,
  String? date,
}) => {
  'book': {
    'id': 2,
    'title': title,
    'author': {'name': 'Author'},
    'category': {'name': 'Science'},
    'transaction_type': 'sale',
  },
  'quantity': qty,
  if (type != null) 'transaction_type': type,
  'return_date': date,
  'returned_at': null,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    LibraryCart.shared.clear();
  });
  tearDown(() => LibraryCart.shared.clear());

  test(
    'catalog type defaults to rent only when historical field is absent',
    () {
      final base = {'id': 1, 'title': 'Book', 'price': 20, 'quantity': 2};
      expect(LibraryBook.fromJson(base).transactionType, TransactionType.rent);
      expect(
        LibraryBook.fromJson({...base, 'transaction_type': 'sale'}).isSale,
        isTrue,
      );
      expect(
        () => LibraryBook.fromJson({...base, 'transaction_type': 'unknown'}),
        throwsA(isA<FormatException>()),
      );
    },
  );

  test('mixed payload uses null for sale and validates every rental date', () {
    final now = DateTime(2027, 1, 1);
    final lines = [const CartLine(rent, 1), const CartLine(sale, 2)];
    expect(
      buildOrderItems(lines, {1: '2027-01-02', 2: '2027-01-03'}, now: now),
      [
        {'book_id': 1, 'quantity': 1, 'return_date': '2027-01-02'},
        {'book_id': 2, 'quantity': 2, 'return_date': null},
      ],
    );
    expect(buildOrderItems(lines, {1: '2027-01-01'}, now: now), isNull);
    expect(buildOrderItems(lines, {1: '2027-02-01'}, now: now), isNull);
    expect(buildOrderItems(lines, {1: '2027-02-30'}, now: now), isNull);
    expect(buildOrderItems(lines, {}, now: now), isNull);
    expect(buildOrderItems([const CartLine(sale, 1)], {}, now: now), [
      {'book_id': 2, 'quantity': 1, 'return_date': null},
    ]);
  });

  test('sales are excluded from loan archive and statistics despite catalog type changes', () {
    final received = DateTime(2027, 1, 10, 12);
    final order = {
      'id': 12,
      'status': {'value': 'received'},
      'created_at': received.toIso8601String(),
      'timeline': [
        {'status': 'received', 'at': received.toIso8601String()},
      ],
      'items': [
        historicalItem(title: 'Historical rental', qty: 2, date: '2027-01-18'),
        historicalItem(title: 'Sale', qty: 3, type: 'sale', date: '2027-01-15'),
      ],
    };
    final reader = ReaderLibrary([order]);
    expect(reader.borrows.single.title, 'Historical rental');
    expect(reader.activeCopies, 2);
    final statistics = reader.statistics(DateTime(2027, 1, 11), 1);
    expect(statistics.totalCopies, 2);
    expect(statistics.orderCount, 1);
  });

  testWidgets('sale book display shows purchase price', (tester) async {
    await tester.pumpWidget(
      app(BookDetails(bookId: 2, loadBook: (_, _) async => sale)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Purchase price'), findsOneWidget);
    expect(find.text('Rental price'), findsNothing);
    expect(find.text('Buy • Add to cart'), findsOneWidget);
  });

  testWidgets(
    'sale-only cart has no return picker; mixed cart has one rental picker',
    (tester) async {
      final cart = LibraryCart.shared;
      expect(cart.add(sale), isTrue);
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(app(const CartScreen()));
      expect(find.text('Purchase • no return date'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today_rounded), findsNothing);
      expect(cart.add(rent), isTrue);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.calendar_today_rounded), findsOneWidget);
      expect(find.text('Rental copies'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final method in ['cash_on_delivery', 'card', 'e_wallet']) {
    for (final mixed in [false, true]) {
      testWidgets(
        'checkout with $method and ${mixed ? "mixed" : "sale-only"} cart sends correct payload and success date',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(390, 850));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          final date = DateTime.now()
              .add(const Duration(days: 10))
              .toIso8601String()
              .split('T')
              .first;
          final cart = LibraryCart.shared;
          cart.add(sale);
          if (mixed) cart.add(rent);
          var submitted = false;
          final api = LibraryApi(
            baseUrl: 'https://library.test/api/v1',
            client: MockClient((request) async {
              if (request.url.path.endsWith('/login')) {
                return reply(200, {'token': 'test-token'});
              }
              if (request.url.path.endsWith('/auth/me')) {
                return reply(200, {
                  'address': {
                    'address_text': 'Test address',
                    'latitude': 33.5,
                    'longitude': 36.3,
                  },
                });
              }
              expect(request.url.path, '/api/v1/orders');
              final body = jsonDecode(request.body);
              expect(body['payment_method'], method);
              for (final key in [
                'card_holder',
                'card_last4',
                'wallet_number',
              ]) {
                expect(body.containsKey(key), isFalse);
              }
              expect(body['items'], [
                {'book_id': 2, 'quantity': 1, 'return_date': null},
                if (mixed) {'book_id': 1, 'quantity': 1, 'return_date': date},
              ]);
              submitted = true;
              return reply(201, {'code': 'ORD-12'});
            }),
          );
          await api.authenticate('/auth/login', {}, 'en');
          await tester.pumpWidget(
            app(
              CheckoutScreen(
                totalBooks: mixed ? 2 : 1,
                totalPrice: mixed ? 70 : 50,
                dates: {if (mixed) 1: date},
                api: api,
              ),
            ),
          );
          await tester.pumpAndSettle();
          if (method != 'cash_on_delivery') {
            final l10n = AppLocalizations.of(
              tester.element(find.byType(CheckoutScreen)),
            )!;
            final option = find.text(
              method == 'card' ? l10n.bankCard : l10n.eWallet,
            );
            await tester.ensureVisible(option);
            await tester.tap(option);
            await tester.pumpAndSettle();
          }
          final confirm = find.text(
            AppLocalizations.of(tester.element(find.byType(CheckoutScreen)))!
                .confirmOrder,
          );
          await tester.ensureVisible(confirm);
          await tester.tap(confirm);
          await tester.pumpAndSettle();
          expect(submitted, isTrue);
          expect(find.byType(OrderSuccessScreen), findsOneWidget);
          final success = tester.widget<OrderSuccessScreen>(
            find.byType(OrderSuccessScreen),
          );
          expect(success.earliestReturnDate, mixed ? isNotNull : isNull);
          expect(cart.lines, isEmpty);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'shipment and mixed-order details show only provided tracking and rental dates',
    (tester) async {
      final api = LibraryApi(
        baseUrl: 'https://library.test/api/v1',
        client: MockClient((request) async {
          if (request.url.path.endsWith('/login')) {
            return reply(200, {'token': 'test-token'});
          }
          return reply(200, {
            'id': 12,
            'code': 'ORD-12',
            'status': {'value': 'received', 'label': 'Received'},
            'payment_status': {'value': 'paid', 'label': 'Paid'},
            'payment_method': {'label': 'Cash on delivery'},
            'created_at': '2027-01-01T00:00:00Z',
            'timeline': [],
            'items': [
              historicalItem(title: 'Purchase item', qty: 1, type: 'sale'),
              historicalItem(
                title: 'Rental item',
                qty: 1,
                type: 'rent',
                date: '2027-01-10',
              ),
            ],
            'shipping': {
              'carrier': 'babel',
              'tracking_number': 'TEST-123',
              'status': null,
            },
          });
        }),
      );
      await api.authenticate('/auth/login', {}, 'en');
      await tester.pumpWidget(
        app(OrderDetailsScreen(orderId: 12, api: OrdersApi(api))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Shipping and tracking'), findsOneWidget);
      expect(find.text('TEST-123'), findsOneWidget);
      expect(find.textContaining('Shipment status'), findsNothing);
      expect(find.textContaining('Purchase • No return date'), findsOneWidget);
      expect(find.textContaining('2027-01-10'), findsOneWidget);
    },
  );
}
