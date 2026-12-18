import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/catalog/ui/widgets/book_details_screen.dart';

class BorrowArchiveScreen extends StatefulWidget {
  const BorrowArchiveScreen({super.key});

  @override
  State<BorrowArchiveScreen> createState() => _BorrowArchiveScreenState();
}

class _BorrowArchiveScreenState extends State<BorrowArchiveScreen> {
  int selectedTabIndex = 0;

  final List borrowedBooks = [
    {
      'title': 'The Alchemist',
      'dueText': 'Return Wed, Dec 9',
      'days': 3,
      'unitKey': 'days',
      'status': 'current',
      'coverColor': AppColors.primary,
      'ringColor': AppColors.preparing,
      'progress': 0.35,
    },
    {
      'title': 'Season of Migration to the North',
      'dueText': 'Return Dec 18',
      'days': 12,
      'unitKey': 'days',
      'status': 'current',
      'coverColor': AppColors.dark,
      'ringColor': AppColors.primary,
      'progress': 0.85,
    },
    {
      'title': 'Cities of Salt',
      'dueText': 'Due was Dec 4',
      'days': -2,
      'unitKey': 'late',
      'status': 'overdue',
      'coverColor': AppColors.darkest,
      'ringColor': AppColors.error,
      'progress': 1.0,
    },
    {
      'title': 'Granada Trilogy',
      'dueText': 'Return Dec 15',
      'days': 9,
      'unitKey': 'days',
      'status': 'current',
      'coverColor': AppColors.mid,
      'ringColor': AppColors.primary,
      'progress': 0.65,
    },
  ];

  final List recentlyReturned = [
    {'title': 'Men in the Sun', 'coverColor': AppColors.coverTeal},
  ];

  List get filteredBooks {
    if (selectedTabIndex == 0) {
      return borrowedBooks;
    } else if (selectedTabIndex == 1) {
      return recentlyReturned;
    } else {
      return borrowedBooks.where((b) => b['status'] == 'overdue').toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final List<String> tabs = [t.tabActive, t.tabReturned, t.tabOverdue];

    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkest.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.darkest,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text(
          t.borrowArchive,
          style: const TextStyle(
            color: AppColors.darkest,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterTabs(tabs),
            const SizedBox(height: 18),
            if (selectedTabIndex == 1)
              ...recentlyReturned.map(
                (book) => _buildRecentlyReturnedCard(book, t),
              )
            else ...[
              ...filteredBooks.map((book) => _buildActiveBookCard(book, t)),
              if (selectedTabIndex == 0) ...[
                const SizedBox(height: 14),
                Text(
                  t.recentlyReturned,
                  style: const TextStyle(
                    color: AppColors.darkest,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                ...recentlyReturned.map(
                  (book) => _buildRecentlyReturnedCard(book, t),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(List<String> tabs) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final bool isSelected = selectedTabIndex == index;
          return GestureDetector(
            onTap: () => setState(() => selectedTabIndex = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [AppColors.mid, AppColors.dark],
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                      )
                    : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkest.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppColors.dark,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveBookCard(Map<String, dynamic> book, AppLocalizations t) {
    final bool isOverdue = book['status'] == 'overdue';
    final Color ringColor = book['ringColor'] as Color;
    final String unitLabel = book['unitKey'] == 'late' ? t.late : t.days;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PremiumCard(
        padding: const EdgeInsets.all(12),
        onTap: () {
          Navigator.of(
            context,
            rootNavigator: true,
          ).push(MaterialPageRoute(builder: (_) => const BookDetails()));
        },
        child: Row(
          children: [
            Container(
              width: 44,
              height: 58,
              decoration: BoxDecoration(
                color: book['coverColor'] as Color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book['title'] as String,
                    style: const TextStyle(
                      color: AppColors.darkest,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book['dueText'] as String,
                    style: TextStyle(
                      color: isOverdue ? AppColors.error : Colors.black54,
                      fontSize: 12,
                      fontWeight: isOverdue ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 52,
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      value: book['progress'] as double,
                      strokeWidth: 3.5,
                      backgroundColor: AppColors.lightest,
                      valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${book['days']}',
                        style: TextStyle(
                          color: isOverdue
                              ? AppColors.error
                              : AppColors.darkest,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        unitLabel,
                        style: TextStyle(
                          color: isOverdue ? AppColors.error : Colors.black54,
                          fontSize: 9.5,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentlyReturnedCard(
    Map<String, dynamic> book,
    AppLocalizations t,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PremiumCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 58,
              decoration: BoxDecoration(
                color: book['coverColor'] as Color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book['title'] as String,
                    style: const TextStyle(
                      color: AppColors.darkest,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deliveredBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 13,
                          color: AppColors.delivered,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          t.returned,
                          style: const TextStyle(
                            color: AppColors.delivered,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  borrowedBooks.insert(0, {
                    'title': book['title'],
                    'dueText': 'Return in 14 days',
                    'days': 14,
                    'unitKey': 'days',
                    'status': 'current',
                    'coverColor': book['coverColor'],
                    'ringColor': AppColors.primary,
                    'progress': 1.0,
                  });
                  selectedTabIndex = 0;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${t.borrowAgain}: "${book['title']}"'),
                    backgroundColor: AppColors.dark,
                  ),
                );
              },
              style: TextButton.styleFrom(
                backgroundColor: AppColors.lightest,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                t.borrowAgain,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
