import 'package:flutter/material.dart';
import 'package:library_app/ui/book_details.dart';

class BorrowArchiveScreen extends StatefulWidget {
  const BorrowArchiveScreen({super.key});

  @override
  State<BorrowArchiveScreen> createState() => _BorrowArchiveScreenState();
}

class _BorrowArchiveScreenState extends State<BorrowArchiveScreen> {
  int selectedTabIndex = 0;
  final List<String> tabs = ['Active', 'Returned', 'Overdue'];

  final List borrowedBooks = [
    {
      'title': 'The Alchemist',
      'dueText': 'Return Wed, Dec 9',
      'days': 3,
      'unit': 'days',
      'status': 'current',
      'coverColor': const Color(0xFF8D5B3C),
      'ringColor': const Color(0xFFF5A623),
      'progress': 0.35,
    },
    {
      'title': 'Season of Migration to the North',
      'dueText': 'Return Dec 18',
      'days': 12,
      'unit': 'days',
      'status': 'current',
      'coverColor': const Color(0xFFE62E7A),
      'ringColor': const Color(0xFFE62E7A),
      'progress': 0.85,
    },
    {
      'title': 'Cities of Salt',
      'dueText': 'Due was Dec 4',
      'days': -2,
      'unit': 'late',
      'status': 'overdue',
      'coverColor': const Color(0xFF263238),
      'ringColor': const Color(0xFFD32F2F),
      'progress': 1.0,
    },
    {
      'title': 'Granada Trilogy',
      'dueText': 'Return Dec 15',
      'days': 9,
      'unit': 'days',
      'status': 'current',
      'coverColor': const Color(0xFF5E2B79),
      'ringColor': const Color(0xFFE62E7A),
      'progress': 0.65,
    },
  ];

  final List recentlyReturned = [
    {
      'title': 'Men in the Sun',
      'statusLabel': 'Returned',
      'coverColor': const Color(0xFF880E4F),
    },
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
    const primaryRose = Color(0xFFE62E7A);
    const softPinkBg = Color(0xFFFDF2F6);
    const borderPink = Color(0xFFF3D1DF);
    const textDark = Color(0xFF2E1A2E);
    const textMuted = Color(0xFF757575);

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
          'Borrow Archive',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterTabs(primaryRose, borderPink, textDark),
            const SizedBox(height: 16),
            if (selectedTabIndex == 1)
              ...recentlyReturned.map(
                (book) => _buildRecentlyReturnedCard(
                  book,
                  primaryRose,
                  softPinkBg,
                  borderPink,
                  textDark,
                  textMuted,
                ),
              )
            else ...[
              ...filteredBooks.map(
                (book) => _buildActiveBookCard(
                  book,
                  borderPink,
                  textDark,
                  textMuted,
                ),
              ),
              if (selectedTabIndex == 0) ...[
                const SizedBox(height: 12),
                const Text(
                  'Recently Returned',
                  style: TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 15.5,
                  ),
                ),
                const SizedBox(height: 10),
                ...recentlyReturned.map(
                  (book) => _buildRecentlyReturnedCard(
                    book,
                    primaryRose,
                    softPinkBg,
                    borderPink,
                    textDark,
                    textMuted,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(Color primaryRose, Color borderPink, Color textDark) {
    return Row(
      children: List.generate(tabs.length, (index) {
        final bool isSelected = selectedTabIndex == index;
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                selectedTabIndex = index;
              });
            },
            style: ElevatedButton.styleFrom(
              elevation: isSelected ? 2 : 0,
              backgroundColor: isSelected ? primaryRose : Colors.white,
              foregroundColor: isSelected ? Colors.white : textDark,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: isSelected ? primaryRose : borderPink),
              ),
            ),
            child: Text(
              tabs[index],
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 13.5,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildActiveBookCard(
    Map<String, dynamic> book,
    Color borderPink,
    Color textDark,
    Color textMuted,
  ) {
    final bool isOverdue = book['status'] == 'overdue';
    final Color ringColor = book['ringColor'] as Color;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderPink),
        boxShadow: [
          BoxShadow(
            color: textDark.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BookDetails()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 54,
                decoration: BoxDecoration(
                  color: book['coverColor'] as Color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book['title'] as String,
                      style: TextStyle(
                        color: textDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book['dueText'] as String,
                      style: TextStyle(
                        color: isOverdue ? const Color(0xFFD32F2F) : textMuted,
                        fontSize: 12,
                        fontWeight:
                            isOverdue ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 50,
                height: 50,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 46,
                      height: 46,
                      child: CircularProgressIndicator(
                        value: book['progress'] as double,
                        strokeWidth: 3.5,
                        backgroundColor: borderPink,
                        valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${book['days']}',
                          style: TextStyle(
                            color:
                                isOverdue ? const Color(0xFFD32F2F) : textDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          book['unit'] as String,
                          style: TextStyle(
                            color:
                                isOverdue ? const Color(0xFFD32F2F) : textMuted,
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
      ),
    );
  }

  Widget _buildRecentlyReturnedCard(
    Map<String, dynamic> book,
    Color primaryRose,
    Color softPinkBg,
    Color borderPink,
    Color textDark,
    Color textMuted,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderPink),
        boxShadow: [
          BoxShadow(
            color: textDark.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 54,
            decoration: BoxDecoration(
              color: book['coverColor'] as Color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Colors.white70,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book['title'] as String,
                  style: TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: borderPink.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_box_rounded,
                        size: 13,
                        color: textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        (book['statusLabel'] as String?) ?? 'Returned',
                        style: TextStyle(color: textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {
              setState(() {
                borrowedBooks.insert(0, {
                  'title': book['title'],
                  'dueText': 'Return in 14 days',
                  'days': 14,
                  'unit': 'days',
                  'status': 'current',
                  'coverColor': book['coverColor'],
                  'ringColor': primaryRose,
                  'progress': 1.0,
                });
                selectedTabIndex = 0;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Re-borrowed "${book['title']}"')),
              );
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: softPinkBg,
              foregroundColor: primaryRose,
              side: BorderSide(color: borderPink),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Borrow Again',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
