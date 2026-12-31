import '../../../core/network/endpoints.dart';
import '../../../core/network/library_api.dart';
import '../../../core/network/transaction_type.dart';

class LibraryCategory {
  const LibraryCategory({
    required this.id,
    required this.name,
    this.booksCount,
  });
  final int id;
  final String name;
  final int? booksCount;

  factory LibraryCategory.fromJson(Map<String, dynamic> row) => LibraryCategory(
    id: row['id'] as int,
    name: row['name'] as String,
    booksCount: row['books_count'] as int?,
  );
}

class LibraryBook {
  const LibraryBook({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.price,
    required this.quantity,
    required this.coverUrl,
    this.categoryName,
    this.publishYear,
    this.transactionType = TransactionType.rent,
    this.isFavorite = false,
  });
  final int id;
  final String title;
  final String author;
  final String description;
  final num price;
  final int quantity;
  final String? coverUrl;
  final String? categoryName;
  final int? publishYear;
  final TransactionType transactionType;
  final bool isFavorite;
  bool get isSale => transactionType.isSale;

  static String _readAuthor(Object? value) {
    final name = value is Map ? value['name'] : value;
    return name is String ? name.trim() : '';
  }

  factory LibraryBook.fromJson(Map<String, dynamic> row) => LibraryBook(
    id: row['id'] as int,
    title: row['title'] as String,
    author: _readAuthor(row['author']),
    description: row['description'] as String? ?? '',
    price: row['price'] as num,
    quantity: row['quantity'] as int,
    coverUrl: row['cover_url'] as String?,
    categoryName:
        (row['category'] as Map<String, dynamic>?)?['name'] as String?,
    publishYear: int.tryParse(row['publish_year'].toString()),
    transactionType: TransactionType.fromJson(row['transaction_type']),
    isFavorite: row['is_favorite'] == true,
  );
}

List<T> decodeRows<T>(Object? data, T Function(Map<String, dynamic>) decode) =>
    (data as List<dynamic>)
        .map((row) => decode(row as Map<String, dynamic>))
        .toList();

Future<List<LibraryCategory>> fetchCategories(String language) async =>
    decodeRows(
      (await LibraryApi.shared.request(
        'GET',
        Endpoints.categories,
        language,
      ))['data'],
      LibraryCategory.fromJson,
    );

Future<({List<LibraryBook> books, int lastPage})> fetchBookPage(
  String language, {
  int? categoryId,
  int page = 1,
  bool availableOnly = true,
  String? sort,
}) async {
  final payload = await LibraryApi.shared.request(
    'GET',
    categoryId == null ? Endpoints.books : Endpoints.categoryBooks(categoryId),
    language,
    authenticated: LibraryApi.shared.signedIn,
    query: {
      'page': '$page',
      'available': availableOnly ? '1' : '0',
      if (sort != null) 'sort': sort,
    },
  );
  return (
    books: decodeRows(payload['data'], LibraryBook.fromJson),
    lastPage: (payload['meta'] as Map<String, dynamic>)['last_page'] as int,
  );
}

Future<List<LibraryBook>> fetchBooks(
  String language, {
  int? categoryId,
}) async => (await fetchBookPage(language, categoryId: categoryId)).books;

Future<LibraryBook> fetchBook(int id, String language) async =>
    LibraryBook.fromJson(
      (await LibraryApi.shared.request(
            'GET',
            Endpoints.book(id),
            language,
            authenticated: LibraryApi.shared.signedIn,
          ))['data']
          as Map<String, dynamic>,
    );

Future<({List<LibraryCategory> categories, List<LibraryBook> books})>
searchCatalog(String query, String language) async {
  final response = await LibraryApi.shared.request(
    'GET',
    Endpoints.search,
    language,
    authenticated: LibraryApi.shared.signedIn,
    query: {'q': query},
  );
  final data = response['data'] as Map<String, dynamic>;
  return (
    categories: decodeRows(data['categories'], LibraryCategory.fromJson),
    books: decodeRows(data['books'], LibraryBook.fromJson),
  );
}
