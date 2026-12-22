import 'package:flutter/material.dart';

/// Original cover artwork for the six catalog entries already on the server.
/// Both ID and title must match; never show an unrelated book's artwork if the
/// server later reuses an ID or changes a book's title.
String? bundledCoverAsset(int? id, String title) {
  const titles = {
    1: 'رحلة بين الصفحات',
    2: 'رسائل من المكتبة',
    3: 'مدخل إلى البرمجة',
    4: 'خطوة صغيرة كل يوم',
    5: 'مدن على طريق الحرير',
    6: 'أسئلة عن الكون',
  };
  if (id == null || titles[id] != title.trim()) return null;
  return 'asset/image/cover_$id.jpg';
}

/// An API-provided cover always wins over the bundled artwork. A broken or
/// unavailable cover falls back to the matching local image or existing UI.
class CatalogBookCover extends StatelessWidget {
  const CatalogBookCover({
    super.key,
    required this.bookId,
    required this.title,
    required this.coverUrl,
    required this.placeholder,
    this.width,
    this.height,
  });

  final int? bookId;
  final String title;
  final String? coverUrl;
  final Widget placeholder;
  final double? width;
  final double? height;

  Widget _local() {
    final asset = bundledCoverAsset(bookId, title);
    if (asset == null) return placeholder;
    return Image.asset(
      asset,
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => placeholder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = coverUrl?.trim();
    if (url == null || url.isEmpty) return _local();
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => _local(),
    );
  }
}
