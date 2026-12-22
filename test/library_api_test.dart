import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';
import 'package:library_app/features/orders/data/orders_api.dart';

http.Response reply(Object body, int status) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('uses the locale header and decodes Arabic catalog data', () async {
    final api = LibraryApi(
      baseUrl: 'https://library.test/api/v1',
      client: MockClient((r) async {
        expect(r.headers['accept-language'], 'ar');
        expect(r.url.path, '/api/v1/categories');
        return reply({
          'success': true,
          'data': [
            {'id': 1, 'name': 'روايات وأدب'},
          ],
        }, 200);
      }),
    );
    final categories = decodeRows(
      (await api.request('GET', '/categories', 'ar'))['data'],
      LibraryCategory.fromJson,
    );
    expect(categories.single.name, 'روايات وأدب');
    expect(categories.single.id, 1);
  });

  test('preserves the author from the book details payload', () {
    final row = <String, dynamic>{
      'id': 10,
      'title': 'رحلة بين الصفحات',
      'quantity': 2,
      'price': 100,
      'author': {'id': 6, 'name': ' فريق المكتبة '},
    };
    expect(LibraryBook.fromJson(row).author, 'فريق المكتبة');
    expect(
      LibraryBook.fromJson({...row, 'author': 'اسم المؤلف'}).author,
      'اسم المؤلف',
    );
    expect(LibraryBook.fromJson({...row, 'author': null}).author, isEmpty);
  });

  test('keeps the exact stock message from an order rejection', () async {
    const message = 'الكمية المتوفرة من "رحلة بين الصفحات" هي 2 فقط.';
    final api = LibraryApi(
      baseUrl: 'https://library.test/api/v1',
      client: MockClient((request) async {
        if (request.url.path.endsWith('/login')) {
          return reply({
            'success': true,
            'data': {'token': 'test-token'},
          }, 200);
        }
        return reply({
          'success': false,
          'code': 'insufficient_stock',
          'message': message,
          'errors': {
            'items': ['Generic validation message'],
          },
        }, 409);
      }),
    );
    await api.authenticate('/auth/login', {}, 'ar');
    await expectLater(
      OrdersApi(api).place({}, 'ar'),
      throwsA(
        isA<ApiFailure>()
            .having((error) => error.status, 'status', 409)
            .having((error) => error.message, 'message', message),
      ),
    );
  });

  test(
    'order success requires HTTP 201 and authenticated requests use Bearer',
    () async {
      int submits = 0;
      final api = LibraryApi(
        baseUrl: 'https://library.test/api/v1',
        client: MockClient((r) async {
          if (r.url.path.endsWith('/login')) {
            return reply({
              'success': true,
              'data': {'token': 'test-token'},
            }, 200);
          }
          expect(r.headers['authorization'], 'Bearer test-token');
          expect(r.method, 'POST');
          final body = jsonDecode(r.body);
          expect(body['items'][0]['return_date'], '2027-01-03');
          return reply({
            'success': true,
            'data': {'id': 12, 'code': 'ORD-12'},
          }, ++submits == 1 ? 200 : 201);
        }),
      );
      final orders = OrdersApi(api);
      final order = {
        'items': [
          {'book_id': 1, 'quantity': 1, 'return_date': '2027-01-03'},
        ],
        'address_text': 'Test',
        'latitude': 33.5,
        'longitude': 36.3,
        'payment_method': 'cash_on_delivery',
      };
      await expectLater(orders.place(order, 'ar'), throwsA(isA<ApiFailure>()));
      await api.authenticate('/auth/login', {
        'phone': 'example',
        'password': 'example',
      }, 'ar');
      await expectLater(orders.place(order, 'ar'), throwsA(isA<ApiFailure>()));
      expect((await orders.place(order, 'ar'))['id'], 12);
    },
  );

  test(
    'deletion conflict retains session; confirmed deletion removes it',
    () async {
      var permitted = false;
      const baseUrl = 'https://library.test/api/v1';
      const storage = FlutterSecureStorage();
      final api = LibraryApi(
        baseUrl: baseUrl,
        storage: storage,
        client: MockClient((request) async {
          if (request.url.path.endsWith('/login')) {
            return reply({
              'success': true,
              'data': {'token': 'test-token'},
            }, 200);
          }
          expect(request.url.path, '/api/v1/auth/account');
          expect(request.method, 'DELETE');
          expect(request.headers['authorization'], 'Bearer test-token');
          expect(jsonDecode(request.body), {'password': 'test-only'});
          return permitted
              ? reply({'success': true, 'data': null}, 200)
              : reply({'success': false, 'message': 'Review required'}, 409);
        }),
      );
      await api.authenticate('/auth/login', {}, 'ar');
      await expectLater(
        api.deleteAccount('test-only', 'ar'),
        throwsA(isA<ApiFailure>().having((e) => e.status, 'status', 409)),
      );
      expect(api.signedIn, isTrue);
      expect(
        await storage.read(key: 'library.session.token:$baseUrl'),
        'test-token',
      );

      permitted = true;
      await api.deleteAccount('test-only', 'ar');

      expect(api.signedIn, isFalse);
      expect(await storage.read(key: 'library.session.token:$baseUrl'), isNull);
    },
  );
}
