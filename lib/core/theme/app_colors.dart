import 'package:flutter/material.dart';

/// كل ألوان التطبيق هون. ممنوع كتابة Color(0x...) بأي ملف تاني.
class AppColors {
  AppColors._();

  // ألوان الهوية
  static const darkest = Color(0xFF2E1A2E); // العناوين
  static const dark = Color(0xFF563054); // النص الثانوي
  static const primary = Color(0xFF7D4A78); // الأزرار
  static const mid = Color(0xFFA56B9F); // التدرجات
  static const light = Color(0xFFD2A7C8); // خلفيات ناعمة
  static const lightest = Color(0xFFF2E4F3); // خلفية التطبيق

  // درجات شفافة من الهوية
  static const hint = Color(0x80563054); // نص التلميح بالحقول
  static const lightestMuted = Color(0x99F2E4F3); // نص خافت فوق صورة
  static const tabHighlight = Color(0x59D2A7C8); // التبويب المختار
  static const tabHighlightOff = Color(0x00D2A7C8);

  // الظلال
  static const shadow = Color(0x1A2E1A2E);
  static const shadowSoft = Color(0x0D2E1A2E);
  static const tabBarShadow = Color(0x2E2E1A2E);
  static const buttonShadow = Color(0x59563054);

  // تعتيم صورة الترحيب (من فوق لتحت)
  static const scrimTop = Color(0x332E1A2E);
  static const scrimClear = Color(0x002E1A2E);
  static const scrimBottom = Color(0xE62E1A2E);

  // زجاج فوق الصور
  static const glass = Color(0xBFFFFFFF);
  static const glassBorder = Color(0x80FFFFFF);
  static const glassFaint = Color(0x1FFFFFFF);

  // حالات الطلب والأخطاء
  static const error = Color(0xFFC62828);
  static const preparing = Color(0xFFEF6C00);
  static const preparingBg = Color(0xFFFFF3E0);
  static const sent = Color(0xFF1976D2);
  static const sentBg = Color(0xFFE3F2FD);
  static const delivered = Color(0xFF2E7D32);
  static const deliveredBg = Color(0xFFE8F5E9);

  // متفرقات
  static const mapBackground = Color(0xFFE5ECE9);
  static const coverTeal = Color(0xFF3E6B6B); // غلاف تجريبي
}
