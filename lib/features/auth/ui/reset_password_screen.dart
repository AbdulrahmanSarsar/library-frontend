import 'package:flutter/material.dart';

import '../../../core/network/library_api.dart';
import '../../../core/network/whatsapp_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/whatsapp_verification.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.initialPhone = '', this.api});

  final String initialPhone;
  final LibraryApi? api;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phone = TextEditingController(
    text: widget.initialPhone,
  );
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _requestedPhone;
  String? _error;
  bool _busy = false;

  WhatsAppApi get _api => WhatsAppApi(widget.api ?? LibraryApi.shared);

  Future<void> _requestCode({bool resend = false}) async {
    if (_busy || (!resend && _formKey.currentState?.validate() != true)) {
      return;
    }
    final phone = resend ? _requestedPhone : normalizeLibraryPhone(_phone.text);
    if (phone == null) return;
    final language = apiLanguage(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.requestPasswordReset(phone, language);
      if (!mounted) return;
      setState(() {
        _requestedPhone = phone;
        _code.clear();
      });
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _error = whatsAppFailureMessage(context, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final phone = _requestedPhone;
    if (_busy || phone == null || _formKey.currentState?.validate() != true) {
      return;
    }
    final language = apiLanguage(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.resetPassword(
        phone: phone,
        code: _code.text.trim(),
        password: _password.text,
        passwordConfirmation: _confirmation.text,
        language: language,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Exception catch (error) {
      if (mounted) {
        setState(
          () => _error = whatsAppFailureMessage(
            context,
            error,
            verifyingCode: true,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _changePhone() {
    if (_busy) return;
    setState(() {
      _requestedPhone = null;
      _error = null;
      _code.clear();
      _password.clear();
      _confirmation.clear();
    });
  }

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phone = _requestedPhone;
    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.darkest,
        title: Text(words(context, 'استرجاع كلمة المرور', 'Reset password')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.lock_reset_rounded,
                  color: AppColors.primary,
                  size: 58,
                ),
                const SizedBox(height: 16),
                Text(
                  phone == null
                      ? words(
                          context,
                          'أدخل رقم حسابك لطلب رمز استرجاع عبر واتساب.',
                          'Enter your account phone number to request a reset code via WhatsApp.',
                        )
                      : words(
                          context,
                          'إذا كان الرقم مرتبطاً بحساب، فقد يصلك رمز على واتساب. أدخل الرمز وكلمة المرور الجديدة.',
                          'If an account exists for this number, you may receive a code on WhatsApp. Enter the code and your new password.',
                        ),
                  style: const TextStyle(color: AppColors.dark, fontSize: 15),
                ),
                const SizedBox(height: 18),
                if (phone == null) ...[
                  TextFormField(
                    key: const Key('reset-phone'),
                    controller: _phone,
                    enabled: !_busy,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    decoration: whatsAppFieldDecoration(
                      words(context, 'رقم الموبايل', 'Mobile number'),
                      hint: '0944 127 788',
                    ),
                    validator: (value) =>
                        normalizeLibraryPhone(value ?? '') != null
                        ? null
                        : words(
                            context,
                            'أدخل رقم موبايل سورياً صحيحاً.',
                            'Enter a valid Syrian mobile number.',
                          ),
                  ),
                  WhatsAppInlineError(_error),
                  const SizedBox(height: 16),
                  WhatsAppActionButton(
                    key: const Key('request-reset-code'),
                    label: words(context, 'طلب رمز التحقق', 'Request code'),
                    busy: _busy,
                    onPressed: _requestCode,
                  ),
                ] else ...[
                  Text(
                    phone,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  WhatsAppCodeField(
                    key: const Key('reset-code'),
                    controller: _code,
                    enabled: !_busy,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('reset-password'),
                    controller: _password,
                    enabled: !_busy,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    maxLength: 16,
                    autofillHints: const [AutofillHints.newPassword],
                    decoration: whatsAppFieldDecoration(
                      words(context, 'كلمة المرور الجديدة', 'New password'),
                    ),
                    validator: (value) =>
                        (value?.length ?? 0) >= 8 && (value?.length ?? 0) <= 16
                        ? null
                        : words(
                            context,
                            'استخدم من 8 إلى 16 محرفاً.',
                            'Use 8 to 16 characters.',
                          ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('reset-password-confirmation'),
                    controller: _confirmation,
                    enabled: !_busy,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    maxLength: 16,
                    decoration: whatsAppFieldDecoration(
                      words(
                        context,
                        'تأكيد كلمة المرور الجديدة',
                        'Confirm new password',
                      ),
                    ),
                    validator: (value) =>
                        value != null &&
                            value.isNotEmpty &&
                            value == _password.text
                        ? null
                        : words(
                            context,
                            'كلمتا المرور غير متطابقتين.',
                            'Passwords do not match.',
                          ),
                  ),
                  WhatsAppInlineError(_error),
                  const SizedBox(height: 12),
                  WhatsAppActionButton(
                    key: const Key('submit-reset-password'),
                    label: words(
                      context,
                      'تغيير كلمة المرور',
                      'Reset password',
                    ),
                    busy: _busy,
                    onPressed: _resetPassword,
                  ),
                  TextButton(
                    onPressed: _busy ? null : () => _requestCode(resend: true),
                    child: Text(
                      words(context, 'طلب رمز جديد', 'Request a new code'),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _changePhone,
                    child: Text(words(context, 'تغيير الرقم', 'Change number')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
