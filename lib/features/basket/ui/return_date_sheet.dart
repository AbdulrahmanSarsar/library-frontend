import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';

// دالة استدعاء النافذة المنبثقة (الواجهة 09) فوق الشريط السفلي
Future<String?> showReturnDatePickerSheet(
  BuildContext context, {
  required String bookTitle,
  required DateTime initialDate,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true, // ضروري جداً ليغطي الشريط السفلي العائم
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) =>
        _ReturnDateBottomSheet(bookTitle: bookTitle, initialDate: initialDate),
  );
}

class _ReturnDateBottomSheet extends StatefulWidget {
  final String bookTitle;
  final DateTime initialDate;
  const _ReturnDateBottomSheet({
    required this.bookTitle,
    required this.initialDate,
  });

  @override
  State<_ReturnDateBottomSheet> createState() => _ReturnDateBottomSheetState();
}

class _ReturnDateBottomSheetState extends State<_ReturnDateBottomSheet> {
  int _selectedDurationIndex = -1;
  final _baseDate = DateUtils.dateOnly(DateTime.now());
  late DateTime _selectedDate;
  late DateTime _month;
  DateTime _after(int days) =>
      DateTime(_baseDate.year, _baseDate.month, _baseDate.day + days);

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDate;
    _selectedDate = initial.isBefore(_after(1)) || initial.isAfter(_after(30))
        ? _after(14)
        : initial;
    _month = DateTime(_selectedDate.year, _selectedDate.month);
    _selectedDurationIndex = List.generate(
      4,
      (i) => _after(i == 3 ? 30 : (i + 1) * 7),
    ).indexWhere((date) => DateUtils.isSameDay(date, _selectedDate));
  }

  void _selectDuration(int index) => setState(() {
    _selectedDurationIndex = index;
    _selectedDate = _after(index == 3 ? 30 : (index + 1) * 7);
    _month = DateTime(_selectedDate.year, _selectedDate.month);
  });

  void _shiftMonth(int offset) => setState(() {
    _month = DateTime(_month.year, _month.month + offset);
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = MaterialLocalizations.of(context);
    final firstDay = locale.firstDayOfWeekIndex;
    final offset = (_month.weekday % 7 - firstDay) % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final weekDays = List.generate(
      7,
      (i) => locale.narrowWeekdays[(firstDay + i) % 7],
    );
    final List<String> durations = [
      t.duration1Week,
      t.duration2Weeks,
      t.duration3Weeks,
      t.duration1Month,
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. مقبض السحب العلوي
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.light,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),

            // 2. العنوان مع اسم الكتاب
            Text(
              t.returnDateForBook(widget.bookTitle),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkest,
              ),
            ),
            const SizedBox(height: 16),

            // 3. كبسولات المدة السريعة (أسبوع، أسبوعان، 3 أسابيع، شهر)
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                itemCount: durations.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final isSelected = _selectedDurationIndex == index;
                  return GestureDetector(
                    onTap: () => _selectDuration(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [AppColors.mid, AppColors.dark],
                                begin: Alignment.centerRight,
                                end: Alignment.centerLeft,
                              )
                            : null,
                        color: isSelected ? null : AppColors.lightest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        durations[index],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : AppColors.dark,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // 4. شريط الشهر والأسهم
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed:
                      DateTime(
                        _month.year,
                        _month.month,
                      ).isAfter(DateTime(_after(1).year, _after(1).month))
                      ? () => _shiftMonth(-1)
                      : null,
                  icon: const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.dark,
                  ),
                ),
                Text(
                  locale.formatMonthYear(_month),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkest,
                  ),
                ),
                IconButton(
                  onPressed:
                      _month.isBefore(
                        DateTime(_after(30).year, _after(30).month),
                      )
                      ? () => _shiftMonth(1)
                      : null,
                  icon: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.dark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // 5. أسماء أيام الأسبوع
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: weekDays
                  .map(
                    (day) => SizedBox(
                      width: 36,
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black45,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),

            // 6. شبكة أيام الشهر (1 إلى 31)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 1.1,
              ),
              // إزاحة يومين لأن 1 كانون الأول 2026 يوافق يوم الثلاثاء
              itemCount: days + offset,
              itemBuilder: (context, index) {
                if (index < offset) return const SizedBox.shrink();
                final day = index - offset + 1;
                final date = DateTime(_month.year, _month.month, day);
                final isPast =
                    date.isBefore(_after(1)) || date.isAfter(_after(30));
                final isToday = DateUtils.isSameDay(date, _baseDate);
                final isSelected = DateUtils.isSameDay(date, _selectedDate);

                return GestureDetector(
                  onTap: isPast
                      ? null
                      : () {
                          setState(() {
                            _selectedDate = date;
                            _selectedDurationIndex = -1;
                          });
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.primary, width: 1.5)
                          : null,
                    ),
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected || isToday
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isPast
                            ? Colors.black26
                            : isSelected
                            ? Colors.white
                            : AppColors.darkest,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // 7. ملاحظة الحد الأقصى للاستعارة
            Text(
              t.maxBorrowNote,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
            const SizedBox(height: 16),

            // 8. زر تأكيد الموعد
            PremiumButton(
              text: t.confirmDate(locale.formatMediumDate(_selectedDate)),
              // إرجاع التاريخ المختار إلى شاشة السلة وتحديث البطاقة
              onTap: () => Navigator.pop(
                context,
                _selectedDate.toIso8601String().split('T').first,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
