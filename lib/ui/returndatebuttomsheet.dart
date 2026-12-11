import 'package:flutter/material.dart';

class ReturnDateBottomSheet extends StatefulWidget {
  final String bookTitle;

  const ReturnDateBottomSheet({super.key, required this.bookTitle});

  @override
  State<ReturnDateBottomSheet> createState() => _ReturnDateBottomSheetState();
}

class _ReturnDateBottomSheetState extends State<ReturnDateBottomSheet> {
  // Start date (Today) and max limit (30 days)
  final DateTime _today = DateTime(2026, 12, 6);
  late DateTime _maxDate;
  late DateTime _selectedDate;
  late DateTime _displayedMonth;

  // Quick duration options
  final List _quickDurations = [
    {'label': '1 Week', 'days': 7},
    {'label': '2 Weeks', 'days': 14},
    {'label': '3 Weeks', 'days': 21},
    {'label': '1 Month', 'days': 30},
  ];
  int _selectedDurationIndex = 1; // "2 Weeks" selected by default

  final List<String> _weekDays = [
    'Sat',
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
  ];
  final List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final List<String> _weekDayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _maxDate = _today.add(const Duration(days: 30));
    _selectedDate = _today.add(const Duration(days: 14));
    _displayedMonth = DateTime(_today.year, _today.month);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatEnglishDate(DateTime date) {
    final dayName = _weekDayNames[date.weekday - 1];
    final monthName = _months[date.month - 1];
    return '$dayName, $monthName ${date.day}';
  }

  // Generate month days with leading empty slots starting from Saturday
  List<DateTime?> _generateMonthDays(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final startOffset = (firstDay.weekday % 7 + 1) % 7;

    final List<DateTime?> days = List.filled(startOffset, null, growable: true);
    for (int d = 1; d <= daysInMonth; d++) {
      days.add(DateTime(month.year, month.month, d));
    }
    return days;
  }

  @override
  Widget build(BuildContext context) {
    final monthDays = _generateMonthDays(_displayedMonth);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Top drag handle
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD2A7C8).withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Title
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Return Date for "${widget.bookTitle}"',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E1A2E),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Quick duration pills
              Row(
                children: List.generate(_quickDurations.length, (index) {
                  final isSelected = _selectedDurationIndex == index;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDurationIndex = index;
                          final daysToAdd =
                              _quickDurations[index]['days'] as int;
                          _selectedDate = _today.add(Duration(days: daysToAdd));
                          _displayedMonth = DateTime(
                            _selectedDate.year,
                            _selectedDate.month,
                          );
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: EdgeInsets.only(right: index == 3 ? 0 : 8),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFFA56B9F),
                                    Color(0xFF563054),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                )
                              : null,
                          color: isSelected
                              ? null
                              : const Color(0xFFF2E4F3).withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          _quickDurations[index]['label'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF563054),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 18),

              // 4. Month navigation bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildMonthArrow(
                    icon: Icons.chevron_left_rounded,
                    onTap: () {
                      setState(() {
                        _displayedMonth = DateTime(
                          _displayedMonth.year,
                          _displayedMonth.month - 1,
                        );
                      });
                    },
                  ),
                  Text(
                    '${_months[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E1A2E),
                    ),
                  ),
                  _buildMonthArrow(
                    icon: Icons.chevron_right_rounded,
                    onTap: () {
                      setState(() {
                        _displayedMonth = DateTime(
                          _displayedMonth.year,
                          _displayedMonth.month + 1,
                        );
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 5. Weekdays header
              Row(
                children: _weekDays
                    .map(
                      (day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF7D4A78),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),

              // 6. Calendar days grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: monthDays.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final date = monthDays[index];
                  if (date == null) return const SizedBox.shrink();

                  final isToday = _isSameDay(date, _today);
                  final isSelected = _isSameDay(date, _selectedDate);
                  final isDisabled =
                      date.isBefore(_today) || date.isAfter(_maxDate);
                  final isInRange =
                      date.isAfter(_today) && date.isBefore(_selectedDate);

                  return GestureDetector(
                    onTap: isDisabled
                        ? null
                        : () {
                            setState(() {
                              _selectedDate = date;
                              _selectedDurationIndex = -1;
                            });
                          },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [Color(0xFFA56B9F), Color(0xFF563054)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isSelected
                            ? null
                            : isInRange
                                ? const Color(0xFFF2E4F3)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: isToday && !isSelected
                            ? Border.all(
                                color: const Color(0xFFA56B9F),
                                width: 1.5,
                              )
                            : null,
                      ),
                      child: Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: (isSelected || isToday)
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : isDisabled
                                  ? const Color(0xFFD2A7C8)
                                      .withValues(alpha: 0.6)
                                  : const Color(0xFF2E1A2E),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // 7. Max duration note
              Text(
                'You can select a date up to ${_months[_maxDate.month - 1]} ${_maxDate.day} (30 days)',
                style: const TextStyle(fontSize: 12, color: Color(0xFF7D4A78)),
              ),
              const SizedBox(height: 14),

              // 8. Confirm button
              Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFA56B9F), Color(0xFF563054)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF563054).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, _selectedDate);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Confirm Date: ${_formatEnglishDate(_selectedDate)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthArrow({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xFFF2E4F3).withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xFF563054), size: 20),
      ),
    );
  }
}
