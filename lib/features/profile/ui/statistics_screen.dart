import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_card.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int selectedPeriodIndex = 1; // 0: 3 Months, 1: 6 Months, 2: 1 Year

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final List<String> periods = [
      t.period3Months,
      t.period6Months,
      t.period1Year,
    ];

    final List periodDatasets = [
      {
        'total': '8',
        'subtitle': 'books in 3 months',
        'genre': t.catNovels,
        'genreSub': '5 of 8 books · 63%',
        'bars': [('Oct', 2, false), ('Nov', 4, true), ('Dec', 2, false)],
        'orders': [
          (t.statusDelivered, 3, 0.75, AppColors.delivered),
          (t.statusShipped, 1, 0.25, AppColors.sent),
          (t.statusPreparing, 0, 0.0, AppColors.preparing),
        ],
      },
      {
        'total': '14',
        'subtitle': 'books in 6 months',
        'genre': t.catNovels,
        'genreSub': '9 of 14 books · 64%',
        'bars': [
          ('Jul', 1, false),
          ('Aug', 2, false),
          ('Sep', 3, false),
          ('Oct', 2, false),
          ('Nov', 4, true),
          ('Dec', 2, false),
        ],
        'orders': [
          (t.statusDelivered, 5, 0.72, AppColors.delivered),
          (t.statusShipped, 1, 0.16, AppColors.sent),
          (t.statusPreparing, 1, 0.16, AppColors.preparing),
        ],
      },
      {
        'total': '26',
        'subtitle': 'books in 1 year',
        'genre': t.catNovels,
        'genreSub': '17 of 26 books · 65%',
        'bars': [
          ('Q1', 5, false),
          ('Q2', 6, false),
          ('Q3', 6, false),
          ('Q4', 9, true),
        ],
        'orders': [
          (t.statusDelivered, 11, 0.85, AppColors.delivered),
          (t.statusShipped, 1, 0.10, AppColors.sent),
          (t.statusPreparing, 1, 0.10, AppColors.preparing),
        ],
      },
    ];

    final data = periodDatasets[selectedPeriodIndex];
    final bars = data['bars'] as List<(String, int, bool)>;
    final orders = data['orders'] as List<(String, int, double, Color)>;
    final maxBarVal = bars.map((e) => e.$2).reduce((a, b) => a > b ? a : b);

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
          t.myStatistics,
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
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(periods.length, (index) {
                final isSelected = selectedPeriodIndex == index;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: GestureDetector(
                    onTap: () => setState(() => selectedPeriodIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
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
                        periods[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.dark,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.booksBorrowed,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        data['total'] as String,
                        style: const TextStyle(
                          color: AppColors.darkest,
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        data['subtitle'] as String,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 135,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: bars.map((bar) {
                        final double barHeight = maxBarVal > 0
                            ? (bar.$2 / maxBarVal) * 85
                            : 10;
                        final bool isHighlight = bar.$3;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${bar.$2}',
                              style: TextStyle(
                                color: isHighlight
                                    ? AppColors.primary
                                    : Colors.black54,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 34,
                              height: barHeight.clamp(12.0, 85.0),
                              decoration: BoxDecoration(
                                color: isHighlight
                                    ? AppColors.primary
                                    : AppColors.primary.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              bar.$1,
                              style: TextStyle(
                                color: isHighlight
                                    ? AppColors.darkest
                                    : Colors.black54,
                                fontWeight: isHighlight
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.ordersByStatus,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...orders.map((order) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.$1,
                                style: const TextStyle(
                                  color: AppColors.darkest,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${order.$2}',
                                style: const TextStyle(
                                  color: AppColors.darkest,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: order.$3,
                              minHeight: 7,
                              backgroundColor: AppColors.lightest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                order.$4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),
            PremiumCard(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.light,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.darkest,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.favoriteGenre(data['genre'] as String),
                          style: const TextStyle(
                            color: AppColors.darkest,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data['genreSub'] as String,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
