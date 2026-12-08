import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/catalog/ui/book_details_screen.dart';
import 'package:library_app/features/catalog/ui/category_books_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();

  final List books = [
    {
      'title': 'Men in the Sun',
      'author': 'Ghassan Kanafani',
      'price': '2,000 SYP',
      'available': '4 available',
    },
    {
      'title': 'Season of Migration',
      'author': 'Tayeb Salih',
      'price': '2,500 SYP',
      'available': '5 available',
    },
    {
      'title': 'Granada Trilogy',
      'author': 'Radwa Ashour',
      'price': '3,000 SYP',
      'available': '2 available',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightest,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 95),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Search",
                style: TextStyle(
                  color: AppColors.darkest,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: "Search for a book, author, or category",
                  fillColor: Colors.white,
                  filled: true,
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.black54,
                    ),
                    onPressed: () => searchController.clear(),
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                "Categories",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkest,
                ),
              ),
              const SizedBox(height: 8),
              PremiumCard(
                padding: EdgeInsets.zero,
                radius: 22,
                // Material شفاف مشان تبين موجة الضغط تبع ListTile
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ClassificationBooks(),
                        ),
                      );
                    },
                    title: const Text(
                      "History",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text("14 books"),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.lightest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.book, color: AppColors.primary),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Books",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkest,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    "3 results",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: books.length,
                itemBuilder: (context, i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PremiumCard(
                      padding: EdgeInsets.zero,
                      radius: 22,
                      // Material شفاف مشان تبين موجة الضغط تبع ListTile
                      child: Material(
                        type: MaterialType.transparency,
                        child: ListTile(
                          onTap: () {
                            Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(
                                builder: (_) => const BookDetails(),
                              ),
                            );
                          },
                          leading: const Icon(
                            Icons.menu_book,
                            color: AppColors.dark,
                          ),
                          title: Text(
                            books[i]['title'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(books[i]['author'] ?? ''),
                          trailing: Text(
                            books[i]['price'] ?? '',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              const Text(
                "Recent searches",
                style: TextStyle(
                  color: AppColors.dark,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    backgroundColor: Colors.white,
                    label: const Text("The Alchemist"),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  Chip(
                    backgroundColor: Colors.white,
                    label: const Text("Kanafani"),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
