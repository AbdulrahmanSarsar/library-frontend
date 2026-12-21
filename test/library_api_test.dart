import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';
import 'package:library_app/features/orders/data/orders_api.dart';

http.Response reply(Object body, int status) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

void main() {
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
}
