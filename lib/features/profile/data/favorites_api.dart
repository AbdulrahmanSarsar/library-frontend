import '../../../core/network/endpoints.dart';
import '../../../core/network/library_api.dart';
import '../../catalog/data/categories_api.dart';

class FavoritesApi {
  const FavoritesApi(this.api);
  final LibraryApi api;

  Future<({List<LibraryBook> books, int total, int lastPage})> list(
    String language, {
    int page = 1,
  }) async {
    final payload = await api.request(
      'GET',
      Endpoints.favorites,
      language,
      authenticated: true,
      query: {'page': '$page'},
    );
    final meta = payload['meta'] as Map<String, dynamic>;
    return (
      books: decodeRows(payload['data'], LibraryBook.fromJson),
      total: meta['total'] as int,
      lastPage: meta['last_page'] as int,
    );
  }

  Future<void> setFavorite(int id, bool favorite, String language) async {
    await api.request(
      favorite ? 'POST' : 'DELETE',
      Endpoints.favorite(id),
      language,
      authenticated: true,
    );
  }
}
