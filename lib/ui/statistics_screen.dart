import 'package:flutter/material.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int selectedPeriodIndex = 1; // 0: 3 Months, 1: 6 Months, 2: 1 Year
  final List<String> periods = ['3 Months', '6 Months', '1 Year'];

  List get periodDatasets => [
        {
          'total': '8',
          'subtitle': 'books in 3 months',
          'genre': 'Novels',
          'genreSub': '5 of 8 books · 63%',
          'bars': [
            ('Oct', 2, false),
            ('Nov', 4, true),
            ('Dec', 2, false),
          ],
          'orders': [
            ('Delivered', 3, 0.75, const Color(0xFF2E7D32)),
            ('Shipped', 1, 0.25, const Color(0xFF1E88E5)),
            ('Preparing', 0, 0.0, const Color(0xFFE65100)),
          ],
        },
        {
          'total': '14',
          'subtitle': 'books in 6 months',
          'genre': 'Novels',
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
            ('Delivered', 5, 0.72, const Color(0xFF2E7D32)),
            ('Shipped', 1, 0.16, const Color(0xFF1E88E5)),
            ('Preparing', 1, 0.16, const Color(0xFFE65100)),
          ],
        },
        {
          'total': '26',
          'subtitle': 'books in 1 year',
          'genre': 'Novels',
          'genreSub': '17 of 26 books · 65%',
          'bars': [
            ('Q1', 5, false),
            ('Q2', 6, false),
            ('Q3', 6, false),
            ('Q4', 9, true),
          ],
          'orders': [
            ('Delivered', 11, 0.85, const Color(0xFF2E7D32)),
            ('Shipped', 1, 0.10, const Color(0xFF1E88E5)),
            ('Preparing', 1, 0.10, const Color(0xFFE65100)),
          ],
        },
      ];

  @override
  Widget build(BuildContext context) {
    const primaryRose = Color(0xFFE62E7A);
    const softPinkBg = Color(0xFFFDF2F6);
    const borderPink = Color(0xFFF3D1DF);
    const textDark = Color(0xFF2E1A2E);
    const textMuted = Color(0xFF757575);

    final data = periodDatasets[selectedPeriodIndex];
    final bars = data['bars'] as List<(String, int, bool)>;
    final orders = data['orders'] as List<(String, int, double, Color)>;
    final maxBarVal = bars.map((e) => e.$2).reduce((a, b) => a > b ? a : b);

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
          'My Statistics',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.bold,
            fontSize: 17,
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
                  child: ChoiceChip(
                    label: Text(periods[index]),
                    selected: isSelected,
                    onSelected: (_) =>
                        setState(() => selectedPeriodIndex = index),
                    selectedColor: primaryRose,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : textDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? primaryRose : borderPink,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            _buildCard(
              borderPink: borderPink,
              textDark: textDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Books Borrowed',
                    style: TextStyle(
                      color: textMuted,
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
                          color: textDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 30,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        data['subtitle'] as String,
                        style: const TextStyle(
                          color: textMuted,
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
                        final double barHeight =
                            maxBarVal > 0 ? (bar.$2 / maxBarVal) * 85 : 10;
                        final bool isHighlight = bar.$3;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${bar.$2}',
                              style: TextStyle(
                                color: isHighlight ? primaryRose : textMuted,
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
                                    ? primaryRose
                                    : primaryRose.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              bar.$1,
                              style: TextStyle(
                                color: isHighlight ? textDark : textMuted,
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
            _buildCard(
              borderPink: borderPink,
              textDark: textDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Orders by Status',
                    style: TextStyle(
                      color: textMuted,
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
                                  color: textDark,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${order.$2}',
                                style: const TextStyle(
                                  color: textDark,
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
                              backgroundColor: softPinkBg,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(order.$4),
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
            _buildCard(
              borderPink: borderPink,
              textDark: textDark,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAECD8),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Color(0xFFC47A2C),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Favorite Genre: ${data['genre']}',
                          style: const TextStyle(
                            color: textDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data['genreSub'] as String,
                          style: const TextStyle(
                            color: textMuted,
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

  Widget _buildCard({
    required Color borderPink,
    required Color textDark,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderPink),
        boxShadow: [
          BoxShadow(
            color: textDark.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
