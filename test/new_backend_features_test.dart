import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/features/home/data/notifications_api.dart';
import 'package:library_app/features/home/ui/notifications_screen.dart';
import 'package:library_app/features/orders/data/orders_api.dart';
import 'package:library_app/features/orders/ui/order_details.dart';
import 'package:library_app/features/profile/data/reader_library.dart';
import 'package:library_app/features/profile/ui/borrow_archive_screen.dart';
import 'package:library_app/features/profile/ui/statistics_screen.dart';

http.Response ok(Object? data, {Map<String, dynamic>? meta}) =>
    http.Response.bytes(
      utf8.encode(
        jsonEncode({
          'success': true,
          'data': data,
          if (meta != null) 'meta': meta,
        }),
      ),
      200,
    );

Future<LibraryApi> authenticated(
  Future<http.Response> Function(http.Request) handle,
) async {
  final api = LibraryApi(
    baseUrl: 'https://library.test/api/v1',
    client: MockClient((r) {
      if (r.url.path.endsWith('/login')) {
        return Future.value(ok({'token': 'synthetic-token'}));
      }
      expect(r.headers['authorization'], 'Bearer synthetic-token');
      return handle(r);
    }),
  );
  await api.authenticate('/auth/login', {}, 'en');
  return api;
}

OrderJson order(
  int id,
  String status, {
  String payment = 'unpaid',
  int quantity = 2,
  String? returnedAt,
  String? createdAt,
  String? receivedAt,
  String title = 'Library API book',
  String category = 'Literature',
}) {
  final created =
      createdAt ??
      DateTime.now().subtract(const Duration(days: 5)).toIso8601String();
  final received = receivedAt ?? created;
  return {
    'id': id,
    'code': 'ORD-$id',
    'status': {
      'value': status,
      'label': status == 'cancelled' ? 'Cancelled' : status,
    },
    'payment_status': {'value': payment, 'label': payment},
    'payment_method': {
      'value': 'cash_on_delivery',
      'label': 'Cash on delivery',
    },
    'created_at': created,
    'total_price': 2000,
    'can_confirm_receipt': status == 'sent',
    'timeline': [
      {'status': 'preparing', 'at': created},
      if (status == 'received') {'status': 'received', 'at': received},
      if (status == 'cancelled') {'status': 'cancelled', 'at': created},
    ],
    'items': [
      {
        'id': id,
        'book': {
          'id': 9,
          'title': title,
          'author': {'name': 'API author'},
          'category': {'name': category},
        },
        'quantity': quantity,
        'return_date': DateTime.now()
            .add(const Duration(days: 5))
            .toIso8601String()
            .substring(0, 10),
        'returned_at': returnedAt,
      },
    ],
  };
}

Widget app(Widget home, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('notifications use authentic pagination, mark-read, mark-all and real token endpoint', () async {
    final calls = <String>[];
    final api = await authenticated((r) async {
      calls.add('${r.method} ${r.url.path}');
      expect(r.headers['accept-language'], 'ar');
      switch (r.url.path) {
        case '/api/v1/notifications':
          expect(r.url.queryParameters['page'], '2');
          return ok(
            [
              {
                'id': 'notification-1',
                'title': 'طلبك',
                'body': 'تم الإرسال',
                'type': 'status_changed',
                'order_id': 42,
                'read_at': null,
                'created_at': '2026-12-30T12:00:00Z',
              },
            ],
            meta: {'last_page': 3},
          );
        case '/api/v1/notifications/unread-count':
          return ok({'count': 4});
        case '/api/v1/profile/fcm-token':
          expect(jsonDecode(r.body), {'fcm_token': 'test-device-token'});
          return ok(null);
        default:
          return ok(null);
      }
    });
    final notifications = NotificationsApi(api);
    final page = await notifications.list('ar', 2);
    expect(page.lastPage, 3);
    expect(page.notifications.single.orderId, 42);
    expect(page.notifications.single.isUnread, isTrue);
    expect(page.notifications.single.markedRead().isUnread, isFalse);
    expect(await notifications.unreadCount('ar'), 4);
    await notifications.markRead('notification-1', 'ar');
    await notifications.markAllRead('ar');
    await notifications.updateFcmToken('test-device-token', 'ar');
    expect(calls, [
      'GET /api/v1/notifications',
      'GET /api/v1/notifications/unread-count',
      'PATCH /api/v1/notifications/notification-1/read',
      'PATCH /api/v1/notifications/read-all',
      'POST /api/v1/profile/fcm-token',
    ]);
  });

  test('cancellation is only offered for unpaid preparing orders', () async {
    expect(canCancelOrder(order(1, 'preparing')), isTrue);
    expect(canCancelOrder(order(1, 'preparing', payment: 'paid')), isFalse);
    expect(canCancelOrder(order(1, 'sent')), isFalse);
    expect(canCancelOrder(order(1, 'received')), isFalse);
    expect(canCancelOrder(order(1, 'cancelled')), isFalse);
    final api = await authenticated((r) async {
      expect(r.method, 'POST');
      expect(r.url.path, '/api/v1/orders/42/cancel');
      return ok(order(42, 'cancelled'));
    });
    expect(
      (await OrdersApi(api).cancel(42, 'en'))['status']['value'],
      'cancelled',
    );
  });

  test(
    'reader library visits all pages and computes only received loans',
    () async {
      final api = await authenticated((r) async {
        final page = r.url.queryParameters['page'];
        final data = page == '1'
            ? [
                order(
                  1,
                  'received',
                  quantity: 3,
                  createdAt: '2026-12-01T12:00:00',
                  receivedAt: '2026-12-02T12:00:00',
                ),
                order(2, 'sent', quantity: 9, createdAt: '2026-12-01T12:00:00'),
              ]
            : [
                order(
                  3,
                  'received',
                  quantity: 2,
                  returnedAt: '2026-12-15T12:00:00',
                  createdAt: '2026-12-01T12:00:00',
                  receivedAt: '2026-12-03T12:00:00',
                ),
                order(
                  4,
                  'cancelled',
                  quantity: 8,
                  createdAt: '2026-12-01T12:00:00',
                ),
                order(
                  5,
                  'preparing',
                  quantity: 7,
                  createdAt: '2026-12-01T12:00:00',
                ),
              ];
        return ok(data, meta: {'last_page': 2});
      });
      final library = await ReaderLibrary.load(OrdersApi(api), 'en');
      expect(library.orders.length, 5);
      expect(library.borrows.length, 2);
      expect(library.activeCopies, 3);
      final stats = library.statistics(DateTime(2026, 12, 30, 12), 3);
      expect(stats.totalCopies, 5);
      expect(stats.months, [0, 0, 5]);
      expect(stats.statuses, {
        'received': 2,
        'sent': 1,
        'cancelled': 1,
        'preparing': 1,
      });
      expect(stats.favoriteCategory?.key, 'Literature');
      expect(stats.favoriteCategory?.value, 5);
    },
  );

  testWidgets(
    'notification screen displays backend message and opens its real order',
    (tester) async {
      var read = false;
      var opened = false;
      final api = await authenticated((r) async {
        if (r.url.path == '/api/v1/notifications') {
          return ok(
            [
              {
                'id': 'n-1',
                'type': 'status_changed',
                'title': 'Delivery update from the API',
                'body': 'Real notification body',
                'order_id': 42,
                'created_at': DateTime.now().toIso8601String(),
                'read_at': read ? DateTime.now().toIso8601String() : null,
              },
            ],
            meta: {'last_page': 1},
          );
        }
        if (r.url.path == '/api/v1/notifications/n-1/read') {
          expect(r.method, 'PATCH');
          read = true;
          return ok(null);
        }
        if (r.url.path == '/api/v1/orders/42') {
          opened = true;
          return ok(order(42, 'sent'));
        }
        fail('Unexpected request $r');
      });
      await tester.pumpWidget(
        app(NotificationsScreen(api: NotificationsApi(api))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Delivery update from the API'), findsOneWidget);
      expect(find.text('Real notification body'), findsOneWidget);
      await tester.tap(find.text('Delivery update from the API'));
      await tester.pumpAndSettle();
      expect(read, isTrue);
      expect(opened, isTrue);
      expect(find.byType(OrderDetailsScreen), findsOneWidget);
      expect(find.text('ORD-42'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('order cancellation confirms first and reloads server status', (
    tester,
  ) async {
    var cancelled = false;
    var calls = 0;
    final api = await authenticated((r) async {
      if (r.url.path == '/api/v1/orders/9/cancel') {
        expect(r.method, 'POST');
        calls++;
        cancelled = true;
        return ok(order(9, 'cancelled'));
      }
      return ok(order(9, cancelled ? 'cancelled' : 'preparing'));
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      app(OrderDetailsScreen(orderId: 9, api: OrdersApi(api))),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cancel order'));
    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();
    expect(calls, 0);
    await tester.tap(find.text('Keep order'));
    await tester.pumpAndSettle();
    expect(calls, 0);
    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm cancellation'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('Cancelled'), findsWidgets);
    expect(find.text('Cancel order'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'archive and statistics use the received orders, not demo books',
    (tester) async {
      final api = await authenticated(
        (r) async => ok(
          [
            order(1, 'received', title: 'Actual borrowed title', quantity: 3),
            order(
              2,
              'received',
              title: 'Actual returned title',
              quantity: 2,
              returnedAt: DateTime.now().toIso8601String(),
            ),
            order(3, 'cancelled', title: 'Cancelled title', quantity: 99),
          ],
          meta: {'last_page': 1},
        ),
      );
      final orders = OrdersApi(api);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(app(BorrowArchiveScreen(api: orders)));
      await tester.pumpAndSettle();
      expect(find.text('Actual borrowed title'), findsOneWidget);
      expect(find.text('Actual returned title'), findsOneWidget);
      expect(find.text('Cancelled title'), findsNothing);
      expect(find.text('The Alchemist'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(app(StatisticsScreen(api: orders)));
      await tester.pumpAndSettle();
      expect(find.text('5'), findsWidgets);
      expect(find.textContaining('Literature'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
