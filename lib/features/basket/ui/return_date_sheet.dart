import 'package:flutter/material.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';

// دالة استدعاء النافذة المنبثقة (الواجهة 09) فوق الشريط السفلي
Future<String?> showReturnDatePickerSheet(
  BuildContext context, {
  required String bookTitle,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true, // ضروري جداً ليغطي الشريط السفلي العائم
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ReturnDateBottomSheet(bookTitle: bookTitle),
  );
}

class _ReturnDateBottomSheet extends StatefulWidget {
  final String bookTitle;
  const _ReturnDateBottomSheet({required this.bookTitle});

  @override
  State<_ReturnDateBottomSheet> createState() => _ReturnDateBottomSheetState();
}

class _ReturnDateBottomSheetState extends State<_ReturnDateBottomSheet> {
  int _selectedDurationIndex = 1; // "أسبوعان" محدد افتراضياً كما في التصميم

  // أيام شهر كانون الأول 2026 (يبدأ الثلاثاء 1 كانون الأول)
  final DateTime _baseDate = DateTime(2026, 12, 6); // اليوم الحالي الافتراضي 6
  int _selectedDay = 20; // اليوم المحدد افتراضياً (أسبوعان من 6 -> 20)

  final List<String> _weekDays = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];
  final List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  // تحديث اليوم المختار عند الضغط على إحدى الكبسولات السريعة
  void _selectDuration(int index) {
    setState(() {
      _selectedDurationIndex = index;
      final daysToAdd = (index + 1) * 7; // 7، 14، 21، 28 يوماً
      final targetDate = _baseDate.add(Duration(days: daysToAdd));
      _selectedDay = targetDate.day <= 31 ? targetDate.day : 31;
    });
  }

  String get _formattedSelectedDate {
    return '${_monthNames[11]} $_selectedDay';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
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
                onPressed: () {},
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.dark,
                ),
              ),
              const Text(
                'December 2026',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkest,
                ),
              ),
              IconButton(
                onPressed: () {},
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
            children: _weekDays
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
            itemCount: 31 + 2,
            itemBuilder: (context, index) {
              if (index < 2) return const SizedBox.shrink();
              final day = index - 1;
              final isPast = day < _baseDate.day;
              final isToday = day == _baseDate.day;
              final isSelected = day == _selectedDay;

              return GestureDetector(
                onTap: isPast
                    ? null
                    : () {
                        setState(() {
                          _selectedDay = day;
                        });
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.transparent,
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
            text: t.confirmDate(_formattedSelectedDate),
            // إرجاع التاريخ المختار إلى شاشة السلة وتحديث البطاقة
            onTap: () => Navigator.pop(context, _formattedSelectedDate),
          ),
        ],
      ),
    );
  }
}
