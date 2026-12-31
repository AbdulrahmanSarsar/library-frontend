import 'package:flutter/material.dart';

import '../../../core/network/transaction_type.dart';

import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/catalog/ui/book_details_screen.dart';
import 'package:library_app/features/catalog/ui/category_books_screen.dart';
import 'package:library_app/features/catalog/ui/widget/book_card.dart';

import '../../../core/network/library_api.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/app_state_view.dart';
import '../../../core/widgets/shimmer_skeletons.dart';
import '../../../core/widgets/list_cards_skeleton.dart';
import '../../catalog/data/categories_api.dart';
import '../../orders/data/orders_api.dart';
import '../../search/ui/search_screen.dart';
import '../data/notifications_api.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.refreshSignal});
  final Listenable? refreshSignal;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final TextEditingController searchController = TextEditingController();
  int? _selectedCategoryId;
  String? _language;
  late Future<Map<String, dynamic>> _profileFuture;
  late Future<({String title, DateTime date})?> _returnFuture;
  late Future<int> _unreadFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.refreshSignal?.addListener(_refreshUnread);
  }

  void _refreshUnread() {
    if (!mounted || _language == null) return;
    setState(() {
      _unreadFuture = NotificationsApi(LibraryApi.shared)
          .unreadCount(_language!);
      _returnFuture = _nextReturn(_language!);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshUnread();
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
    );
    _refreshUnread();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = apiLanguage(context);
    if (_language != language) {
      _language = language;
      _profileFuture = LibraryApi.shared.me(language);
      _returnFuture = _nextReturn(language);
      _unreadFuture = NotificationsApi(LibraryApi.shared).unreadCount(language);
    }
  }

  Future<({String title, DateTime date})?> _nextReturn(String language) async {
    final api = OrdersApi(LibraryApi.shared);
    ({String title, DateTime date})? nearest;
    int page = 1;
    int lastPage;
    do {
      final response = await api.list(language, page++);
      lastPage = response.lastPage;
      for (final order in response.orders) {
        if ((order['status'] as Map?)?['value'] != 'received') continue;
        for (final item in (order['items'] as List<dynamic>? ?? [])) {
          if (item is! Map || isSaleItem(item) || item['returned_at'] != null) {
            continue;
          }
          final date = DateTime.tryParse(item['return_date']?.toString() ?? '');
          final title = (item['book'] as Map?)?['title'] as String?;
          if (date != null &&
              title != null &&
              (nearest == null || date.isBefore(nearest.date))) {
            nearest = (title: title, date: date);
          }
        }
      }
    } while (page <= lastPage);
    return nearest;
  }

  @override
  void dispose() {
    widget.refreshSignal?.removeListener(_refreshUnread);
    WidgetsBinding.instance.removeObserver(this);
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.lightest,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 95),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. الشريط العلوي
              FutureBuilder<Map<String, dynamic>>(
                future: _profileFuture,
                builder: (context, snapshot) =>
                    _greeting(context, snapshot.data?['name'] as String?),
              ),
              const SizedBox(height: 16),

              // 2. شريط البحث
              TextField(
                controller: searchController,
                onSubmitted: (value) => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SearchScreen(initialQuery: value),
                  ),
                ),
                decoration: InputDecoration(
                  hintText: t.searchHint,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. بطاقة تذكير الإرجاع
              FutureBuilder<({String title, DateTime date})?>(
                future: _returnFuture,
                builder: (context, snapshot) =>
                    _returnCard(context, snapshot.data),
              ),
              const SizedBox(height: 18),

              // 4. التصنيفات
              Text(
                t.categories,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkest,
                ),
              ),
              const SizedBox(height: 10),
              ApiContent<List<LibraryCategory>>(
                load: fetchCategories,
                loading: const ShimmerEffect(
                  child: SizedBox(
                    height: 38,
                    child: Row(
                      children: [
                        SkeletonBox(width: 68, height: 36, radius: 25),
                        SizedBox(width: 8),
                        SkeletonBox(width: 74, height: 36, radius: 25),
                      ],
                    ),
                  ),
                ),
                builder: (context, categories, retry) => SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = index == 0
                          ? null
                          : categories[index - 1];
                      final isSelected = _selectedCategoryId == category?.id;
                      return ChoiceChip(
                        label: Text(category?.name ?? t.catAll),
                        selected: isSelected,
                        selectedColor: AppColors.dark,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.darkest,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                        onSelected: (_) {
                          setState(() => _selectedCategoryId = category?.id);
                          if (category != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClassificationBooks(
                                  categoryId: category.id,
                                  categoryName: category.name,
                                ),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 5. قائمة الكتب الأفقية (Available now)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t.availableNow,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkest,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ClassificationBooks(
                            categoryId: _selectedCategoryId,
                          ),
                        ),
                      );
                    },
                    child: Text(
                      t.seeAll,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ApiContent<List<LibraryBook>>(
                key: ValueKey(_selectedCategoryId),
                load: (language) =>
                    fetchBooks(language, categoryId: _selectedCategoryId),
                loading: ShimmerEffect(
                  child: SizedBox(
                    height: 270,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(top: 4, bottom: 24),
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 3,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, _) =>
                          const SizedBox(width: 135, child: BookCardSkeleton()),
                    ),
                  ),
                ),
                builder: (context, books, retry) => books.isEmpty
                    ? AppStateView.empty(context)
                    : SizedBox(
                        height: 270,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          padding: const EdgeInsets.only(top: 4, bottom: 24),
                          itemCount: books.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return BookCard(
                              title: book.title,
                              bookId: book.id,
                              coverUrl: book.coverUrl,
                              author: book.author,
                              price: '${book.price} SYP',
                              available:
                                  '${book.isSale ? words(context, "شراء", "Purchase") : words(context, "استعارة", "Rental")} • ${t.availableCount(book.quantity)}',
                              onTap: () {
                                Navigator.of(context, rootNavigator: true).push(
                                  MaterialPageRoute(
                                    builder: (_) => BookDetails(
                                      bookId: book.id,
                                      catalogAuthor: book.author,
                                    ),
                                  ),
                                );
                              },
                              width: 135,
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _greeting(BuildContext context, String? name) {
    final t = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.light,
                child: Text(
                  name?.trim().isNotEmpty == true
                      ? name!.trim().characters.first
                      : '•',
                  style: const TextStyle(
                    color: AppColors.darkest,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.goodEvening,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      name ?? words(context, 'المكتبة', 'Library'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkest,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _openNotifications,
            child: SizedBox(
              width: 46,
              height: 46,
              child: FutureBuilder<int>(
                future: _unreadFuture,
                builder: (context, snapshot) {
                  final count = snapshot.hasData ? snapshot.data! : 0;
                  return Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_outlined,
                        color: AppColors.darkest,
                      ),
                      if (count > 0)
                        PositionedDirectional(
                          top: 2,
                          end: 1,
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 17,
                              minHeight: 17,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              count > 99 ? '99+' : '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _returnCard(
    BuildContext context,
    ({String title, DateTime date})? entry,
  ) {
    final t = AppLocalizations.of(context)!;
    return PremiumCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.dueSoon,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Text(
                  entry?.title ??
                      words(context, 'ما في موعد ظاهر', 'No return date shown'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkest,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry == null
                      ? '—'
                      : '${t.returnPrefix} ${MaterialLocalizations.of(context).formatMediumDate(entry.date)}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 3),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  entry == null
                      ? '—'
                      : '${entry.date.difference(DateUtils.dateOnly(DateTime.now())).inDays}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  t.days,
                  style: const TextStyle(fontSize: 10, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
