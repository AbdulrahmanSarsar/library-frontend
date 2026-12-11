import 'package:flutter/material.dart';
import 'package:library_app/ui/book_details.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final List favoriteBooks = [
    {
      'title': 'Cities of Salt',
      'author': 'Abdul Rahman Munif',
      'price': '3,000 SYP',
      'available': '2 available',
      'coverColor': const Color(0xFF23295E),
      'isFavorite': true,
    },
    {
      'title': "Sophie's World",
      'author': 'Jostein Gaarder',
      'price': '2,500 SYP',
      'available': '3 available',
      'coverColor': const Color(0xFF1F6E78),
      'isFavorite': true,
    },
    {
      'title': 'The Muqaddimah',
      'author': 'Ibn Khaldun',
      'price': '3,500 SYP',
      'available': '4 available',
      'coverColor': const Color(0xFF8C3B2B),
      'isFavorite': true,
    },
    {
      'title': 'Granada Trilogy',
      'author': 'Radwa Ashour',
      'price': '2,800 SYP',
      'available': '2 available',
      'coverColor': const Color(0xFF5A2A78),
      'isFavorite': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    const primaryRose = Color(0xFFE62E7A);
    const softPinkBg = Color(0xFFFDF2F6);
    const borderPink = Color(0xFFF3D1DF);
    const textDark = Color(0xFF2E1A2E);
    const textMuted = Color(0xFF757575);
    const availableGreen = Color(0xFF2E7D32);

    final activeFavorites =
        favoriteBooks.where((book) => book['isFavorite'] == true).toList();

    return Scaffold(
      backgroundColor: softPinkBg,
      appBar: AppBar(
        backgroundColor: softPinkBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderPink),
                  boxShadow: [
                    BoxShadow(
                      color: textDark.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: textDark,
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Favorites',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${activeFavorites.length} saved books',
              style: const TextStyle(
                color: textMuted,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.only(bottom: 90),
                itemCount: activeFavorites.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.62,
                ),
                itemBuilder: (context, index) {
                  final book = activeFavorites[index];
                  return _buildBookFavoriteCard(
                    book,
                    primaryRose,
                    textDark,
                    textMuted,
                    availableGreen,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookFavoriteCard(
    Map<String, dynamic> book,
    Color primaryRose,
    Color textDark,
    Color textMuted,
    Color availableGreen,
  ) {
    final bool isFav = book['isFavorite'] == true;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BookDetails()),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: book['coverColor'] as Color,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book['title'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    height: 2,
                    width: double.infinity,
                    color: Colors.white38,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          book['author'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          setState(() {
                            book['isFavorite'] = !isFav;
                          });
                        },
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            size: 16,
                            color: isFav ? primaryRose : textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            book['title'] as String,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
            ),
          ),
          Text(
            book['author'] as String,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textMuted,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                book['price'] as String,
                style: TextStyle(
                  color: textDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              Text(
                book['available'] as String,
                style: TextStyle(
                  color: availableGreen,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
