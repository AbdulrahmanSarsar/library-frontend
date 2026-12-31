import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../network/library_api.dart';
import '../theme/app_colors.dart';
import 'api_content.dart';

String asciiDigits(String value) {
  return String.fromCharCodes(
    value.runes.map((digit) {
      if (digit >= 0x0660 && digit <= 0x0669) return digit - 0x0660 + 48;
      if (digit >= 0x06f0 && digit <= 0x06f9) return digit - 0x06f0 + 48;
      return digit;
    }),
  );
}

/// The backend's registered phone numbers are Syrian mobile numbers.
/// Convert supported display formats to the same canonical E.164 value.
String? normalizeLibraryPhone(String value) {
  final phone = asciiDigits(value).replaceAll(RegExp(r'[\s()-]'), '');
  if (RegExp(r'^09[0-9]{8}$').hasMatch(phone)) {
    return '+963${phone.substring(1)}';
  }
  if (RegExp(r'^9[0-9]{8}$').hasMatch(phone)) return '+963$phone';
  if (RegExp(r'^\+9639[0-9]{8}$').hasMatch(phone)) return phone;
  if (RegExp(r'^9639[0-9]{8}$').hasMatch(phone)) return '+$phone';
  if (RegExp(r'^009639[0-9]{8}$').hasMatch(phone)) {
    return '+${phone.substring(2)}';
  }
  return null;
}

String whatsAppFailureMessage(
  BuildContext context,
  Object error, {
  bool verifyingCode = false,
}) {
  if (error case ApiFailure(:final status)) {
    switch (status) {
      case 401:
        return words(
          context,
          'يرجى تسجيل الدخول من جديد.',
          'Please sign in again.',
        );
      case 403:
        return words(
          context,
          'الخدمة غير متاحة لهذا الحساب.',
          'This feature is unavailable for this account.',
        );
      case 422:
        return verifyingCode
            ? words(
                context,
                'رمز التحقق غير صالح أو انتهت صلاحيته. تأكّد منه أو اطلب رمزاً جديداً.',
                'The code is invalid or expired. Check it or request a new code.',
              )
            : words(
                context,
                'تأكّد من البيانات وأعد المحاولة.',
                'Check the details and try again.',
              );
      case 429:
        return words(
          context,
          'محاولات كثيرة. انتظر قليلاً قبل المحاولة مرة أخرى.',
          'Too many attempts. Wait a little before trying again.',
        );
      case 503:
      case 404:
        return words(
          context,
          'خدمة واتساب غير متاحة حالياً. حاول لاحقاً.',
          'WhatsApp is temporarily unavailable. Try again later.',
        );
    }
  }
  // Never expose provider errors, credentials, or account existence.
  return words(
    context,
    'تعذّر التأكّد من نتيجة العملية. تحقّق من اتصالك وحاول لاحقاً.',
    'Could not confirm the result. Check your connection and try again.',
  );
}

InputDecoration whatsAppFieldDecoration(String label, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.hint),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorMaxLines: 3,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );
}

class WhatsAppCodeField extends StatelessWidget {
  const WhatsAppCodeField({
    super.key,
    required this.controller,
    required this.enabled,
  });

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      textDirection: TextDirection.ltr,
      keyboardType: TextInputType.number,
      autofillHints: const [AutofillHints.oneTimeCode],
      enableSuggestions: false,
      autocorrect: false,
      maxLength: 6,
      inputFormatters: [
        TextInputFormatter.withFunction(
          (oldValue, newValue) =>
              newValue.copyWith(text: asciiDigits(newValue.text)),
        ),
        FilteringTextInputFormatter.digitsOnly,
      ],
      decoration: whatsAppFieldDecoration(
        words(context, 'رمز التحقق', 'Verification code'),
        hint: '000000',
      ),
      validator: (value) => RegExp(r'^[0-9]{6}$').hasMatch(value?.trim() ?? '')
          ? null
          : words(
              context,
              'أدخل رمز التحقق المكوّن من 6 أرقام.',
              'Enter the six-digit verification code.',
            ),
    );
  }
}

class WhatsAppActionButton extends StatelessWidget {
  const WhatsAppActionButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onPressed: busy ? null : onPressed,
      child: busy
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: words(context, 'جارٍ التنفيذ', 'Working'),
              ),
            )
          : Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
    ),
  );
}

class WhatsAppInlineError extends StatelessWidget {
  const WhatsAppInlineError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Semantics(
        liveRegion: true,
        child: Text(text, style: const TextStyle(color: AppColors.error)),
      ),
    );
  }
}
