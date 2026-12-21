import 'package:flutter/material.dart';

import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../catalog/data/categories_api.dart';
import '../../catalog/ui/book_details_screen.dart';
import '../../catalog/ui/category_books_screen.dart';
import 'search_skeleton.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});
  final String initialQuery;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  String _term = '';

  @override
  void initState() {
    super.initState();
    _query.text = widget.initialQuery;
    _term = widget.initialQuery.trim();
  }

  void _submit() => setState(() => _term = _query.text.trim());

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(words(context, 'البحث', 'Search'))),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        TextField(
          controller: _query,
          maxLength: 255,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: words(
              context,
              'كتاب أو مؤلف أو تصنيف',
              'Book, author, or category',
            ),
            suffixIcon: IconButton(
              onPressed: _submit,
              icon: const Icon(Icons.search),
            ),
          ),
        ),
        if (_term.isNotEmpty)
          ApiContent<
            ({List<LibraryCategory> categories, List<LibraryBook> books})
          >(
            key: ValueKey(_term),
            load: (language) => searchCatalog(_term, language),
            loading: const SearchSkeleton(),
            builder: (context, data, retry) => Column(
              children: [
                if (data.categories.isEmpty && data.books.isEmpty)
                  AppStateView.empty(context),
                for (final c in data.categories)
                  ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: Text(c.name),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ClassificationBooks(
                          categoryId: c.id,
                          categoryName: c.name,
                        ),
                      ),
                    ),
                  ),
                for (final b in data.books)
                  ListTile(
                    leading: const Icon(Icons.menu_book),
                    title: Text(b.title),
                    subtitle: Text(b.author),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => BookDetails(bookId: b.id),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}
