import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../network/library_api.dart';
import '../theme/app_colors.dart';
import 'api_content.dart';

String? validatedEmail(String value) {
  final email = value.trim();
  if (email.length > 254 ||
      !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return null;
  }
  return email;
}

String? validateEmailField(BuildContext context, String? email) =>
    validatedEmail(email ?? '') == null
    ? words(context, 'أدخل بريداً إلكترونياً صحيحاً.', 'Enter a valid email.')
    : null;

String emailFailureMessage(
  BuildContext context,
  Object error, {
  bool verifyingCode = false,
  bool requestingProfile = false,
}) {
  if (error case ApiFailure(:final status)) {
    switch (status) {
      case 401:
        return words(context, 'سجّل الدخول مجدداً.', 'Please sign in again.');
      case 422:
        return verifyingCode
            ? words(
                context,
                'تعذّر التحقق من الرمز. تأكّد منه ومن البيانات أو اطلب رمزاً جديداً.',
                'Could not verify the code. Check it and the details or request a new code.',
              )
            : requestingProfile
            ? words(
                context,
                'تعذّر قبول البريد أو كلمة المرور الحالية. تأكّد من البيانات.',
                'Could not accept the email or current password. Check your details.',
              )
            : words(
                context,
                'تأكّد من البيانات وأعد المحاولة.',
                'Check the details and try again.',
              );
      case 409:
        return words(
          context,
          'تعذّر ربط هذا البريد. جرّب بريداً آخر.',
          'This email could not be linked. Try another email.',
        );
      case 429:
        return words(
          context,
          'محاولات كثيرة. انتظر قليلاً قبل المحاولة.',
          'Too many attempts. Wait a little before trying again.',
        );
      case 503:
      case 404:
        return words(
          context,
          'خدمة البريد الإلكتروني غير متاحة حالياً.',
          'Email service is temporarily unavailable.',
        );
    }
  }
  return words(
    context,
    'تعذّر التأكد من النتيجة. تحقّق من الاتصال وحاول لاحقاً.',
    'Could not confirm the result. Check your connection and try again.',
  );
}

InputDecoration emailFieldDecoration(String label) => InputDecoration(
  labelText: label,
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

String _asciiDigits(String value) => String.fromCharCodes(
  value.runes.map((digit) {
    if (digit >= 0x0660 && digit <= 0x0669) return digit - 0x0660 + 48;
    if (digit >= 0x06f0 && digit <= 0x06f9) return digit - 0x06f0 + 48;
    return digit;
  }),
);

class EmailCodeField extends StatelessWidget {
  const EmailCodeField({
    super.key,
    required this.controller,
    required this.enabled,
  });
  final TextEditingController controller;
  final bool enabled;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    enabled: enabled,
    textDirection: TextDirection.ltr,
    keyboardType: TextInputType.number,
    autofillHints: const [AutofillHints.oneTimeCode],
    autocorrect: false,
    enableSuggestions: false,
    maxLength: 6,
    inputFormatters: [
      TextInputFormatter.withFunction(
        (old, next) => next.copyWith(text: _asciiDigits(next.text)),
      ),
      FilteringTextInputFormatter.digitsOnly,
    ],
    decoration: emailFieldDecoration(
      words(context, 'رمز التحقق', 'Verification code'),
    ),
    validator: (value) => RegExp(r'^[0-9]{6}$').hasMatch(value ?? '')
        ? null
        : words(context, 'أدخل رمزاً من 6 أرقام.', 'Enter the six-digit code.'),
  );
}

class EmailActionButton extends StatelessWidget {
  const EmailActionButton({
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

class EmailInlineError extends StatelessWidget {
  const EmailInlineError(this.message, {super.key});
  final String? message;
  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Semantics(
            liveRegion: true,
            child: Text(
              message!,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        );
}
