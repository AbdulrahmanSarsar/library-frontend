import '../../../core/network/endpoints.dart';
import '../../../core/network/library_api.dart';

typedef OrderJson = Map<String, dynamic>;

class OrdersApi {
  const OrdersApi(this.api);
  final LibraryApi api;
  Future<({List<OrderJson> orders, int lastPage})> list(
    String language,
    int page,
  ) async {
    final payload = await api.request(
      'GET',
      Endpoints.orders,
      language,
      authenticated: true,
      query: {'page': '$page'},
    );
    return (
      orders: (payload['data'] as List<dynamic>).cast<OrderJson>(),
      lastPage: (payload['meta'] as Map<String, dynamic>)['last_page'] as int,
    );
  }

  Future<List<OrderJson>> listAll(String language) async {
    final orders = <int, OrderJson>{};
    int page = 1;
    int lastPage;
    do {
      final response = await list(language, page++);
      lastPage = response.lastPage;
      for (final order in response.orders) {
        orders[order['id'] as int] = order;
      }
    } while (page <= lastPage);
    return orders.values.toList();
  }

  Future<OrderJson> cancel(int id, String language) async =>
      (await api.request(
            'POST',
            Endpoints.cancelOrder(id),
            language,
            authenticated: true,
          ))['data']
          as OrderJson;

  Future<OrderJson> details(int id, String language) async =>
      (await api.request(
            'GET',
            Endpoints.order(id),
            language,
            authenticated: true,
          ))['data']
          as OrderJson;
  Future<OrderJson> place(OrderJson body, String language) async =>
      (await api.request(
            'POST',
            Endpoints.orders,
            language,
            body: body,
            authenticated: true,
            expectedStatus: 201,
          ))['data']
          as OrderJson;
  Future<void> confirm(int id, String language) async {
    await api.request(
      'PATCH',
      Endpoints.confirmReceipt(id),
      language,
      body: {'status': 'received'},
      authenticated: true,
    );
  }
}

/// The API remains authoritative if the order changed while the screen was open.
bool canCancelOrder(OrderJson order) =>
    (order['status'] as Map?)?['value'] == 'preparing' &&
    (order['payment_status'] as Map?)?['value'] == 'unpaid';
