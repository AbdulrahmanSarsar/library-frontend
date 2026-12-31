import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lottie/lottie.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/core/widgets/empty_illustration.dart';
import 'package:library_app/features/catalog/data/categories_api.dart';
import 'package:library_app/features/catalog/ui/book_details_screen.dart';
import 'package:library_app/features/profile/data/favorites_api.dart';
import 'package:library_app/features/profile/ui/favorites_screen.dart';

Widget app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

const sample = {
  'id': 42,
  'title': 'Saved book',
  'author': {'name': 'Author'},
  'price': 1000,
  'quantity': 3,
  'is_favorite': true,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'all four original Lottie assets are valid animated compositions',
    () async {
      for (final kind in EmptyKind.values) {
        final bytes = await rootBundle.load('asset/lottie/${kind.name}.json');
        final item = await LottieComposition.fromByteData(bytes);
        expect(item.duration.inMilliseconds, greaterThan(2000));
        expect(item.layers.length, greaterThanOrEqualTo(3));
      }
    },
  );

  testWidgets('favorites use account API and heart removes real saved book', (
    tester,
  ) async {
    final calls = <String>[];
    var saved = true;
    final api = LibraryApi(
      baseUrl: 'https://library.test/api/v1',
      client: MockClient((req) async {
        if (req.url.path.endsWith('/auth/login')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {'token': 'test-token'},
            }),
            200,
          );
        }
        expect(req.headers['authorization'], 'Bearer test-token');
        calls.add('${req.method} ${req.url.path}');
        if (req.method == 'DELETE') saved = false;
        return http.Response(
          jsonEncode({
            'success': true,
            'data': req.method == 'GET' ? (saved ? [sample] : []) : null,
            'meta': {'last_page': 1, 'total': saved ? 1 : 0},
          }),
          200,
        );
      }),
    );
    await api.authenticate('/auth/login', {}, 'en');
    await tester.pumpWidget(app(FavoritesScreen(api: FavoritesApi(api))));
    await tester.pumpAndSettle();
    expect(find.text('Saved book'), findsWidgets);
    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();
    expect(find.byType(EmptyIllustration), findsOneWidget);
    expect(calls, [
      'GET /api/v1/favorites',
      'DELETE /api/v1/favorites/42',
      'GET /api/v1/favorites',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details toggle only after successful mutation', (tester) async {
    final calls = <String>[];
    final api = LibraryApi(
      baseUrl: 'https://library.test/api/v1',
      client: MockClient((req) async {
        if (req.url.path.endsWith('/auth/login')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {'token': 'test-token'},
            }),
            200,
          );
        }
        calls.add(req.method);
        expect(req.url.path, '/api/v1/favorites/42');
        expect(req.headers['authorization'], 'Bearer test-token');
        return http.Response(jsonEncode({'success': true, 'data': null}), 200);
      }),
    );
    await api.authenticate('/auth/login', {}, 'en');
    await tester.pumpWidget(
      app(
        BookDetails(
          bookId: 42,
          loadBook: (_, _) async =>
              LibraryBook.fromJson({...sample, 'is_favorite': false}),
          favoritesApi: FavoritesApi(api),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();
    expect(calls, ['POST', 'DELETE']);
    expect(tester.takeException(), isNull);
  });
}
