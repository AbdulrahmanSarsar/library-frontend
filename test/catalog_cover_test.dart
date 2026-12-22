import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/features/catalog/ui/widget/catalog_book_cover.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const titles = [
    'رحلة بين الصفحات',
    'رسائل من المكتبة',
    'مدخل إلى البرمجة',
    'خطوة صغيرة كل يوم',
    'مدن على طريق الحرير',
    'أسئلة عن الكون',
  ];

  test('matching catalog artwork exists for all six original titles', () async {
    for (var i = 0; i < titles.length; i++) {
      final asset = bundledCoverAsset(i + 1, titles[i]);
      expect(asset, 'asset/image/cover_${i + 1}.jpg');
      expect((await rootBundle.load(asset!)).lengthInBytes, greaterThan(0));
    }
    expect(bundledCoverAsset(1, titles[1]), isNull);
    expect(bundledCoverAsset(7, titles[0]), isNull);
    expect(bundledCoverAsset(null, titles[0]), isNull);
  });

  testWidgets('matching cover uses a local asset when API cover is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CatalogBookCover(
          bookId: 1,
          title: 'رحلة بين الصفحات',
          coverUrl: null,
          placeholder: Icon(Icons.menu_book),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, const AssetImage('asset/image/cover_1.jpg'));
  });

  testWidgets('unrelated book keeps placeholder', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CatalogBookCover(
          bookId: 1,
          title: 'A different book',
          coverUrl: null,
          placeholder: Icon(Icons.menu_book),
        ),
      ),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.menu_book), findsOneWidget);
  });

  testWidgets('a server cover is preferred to bundled artwork', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CatalogBookCover(
          bookId: 1,
          title: 'رحلة بين الصفحات',
          coverUrl: 'https://example.invalid/actual.jpg',
          placeholder: Icon(Icons.menu_book),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      image.image,
      const NetworkImage('https://example.invalid/actual.jpg'),
    );
  });
}
