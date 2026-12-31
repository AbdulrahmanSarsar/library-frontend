import 'package:flutter/material.dart';

import '../../../core/network/email_api.dart';
import '../../../core/network/library_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/email_verification.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.api});
  final LibraryApi? api;
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _requestedEmail;
  String? _error;
  bool _busy = false;
  EmailApi get _api => EmailApi(widget.api ?? LibraryApi.shared);

  Future<void> _request({bool resend = false}) async {
    if (_busy || (!resend && _form.currentState?.validate() != true)) return;
    final email = resend ? _requestedEmail : validatedEmail(_email.text);
    if (email == null) return;
    final language = apiLanguage(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.requestPasswordReset(email, language);
      if (mounted) {
        setState(() {
          _requestedEmail = email;
          _code.clear();
        });
      }
    } on Exception catch (error) {
      if (mounted) setState(() => _error = emailFailureMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final email = _requestedEmail;
    if (_busy || email == null || _form.currentState?.validate() != true) {
      return;
    }
    final language = apiLanguage(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.resetPassword(
        email: email,
        code: _code.text,
        password: _password.text,
        passwordConfirmation: _confirmation.text,
        language: language,
      );
      if (!mounted) return;
      setState(() => _busy = false);
      Navigator.of(context).pop(true);
    } on Exception catch (error) {
      if (mounted) {
        setState(
          () =>
              _error = emailFailureMessage(context, error, verifyingCode: true),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _changeEmail() => setState(() {
    _requestedEmail = null;
    _error = null;
    _code.clear();
    _password.clear();
    _confirmation.clear();
  });

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = _requestedEmail;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: AppColors.lightest,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.darkest,
          title: Text(words(context, 'استرجاع كلمة المرور', 'Reset password')),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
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
                    email == null
                        ? words(
                            context,
                            'أدخل البريد الإلكتروني الموثّق في حسابك لطلب رمز الاسترجاع. إذا لم توثّق بريداً بعد فتواصل مع المكتبة.',
                            'Enter your verified account email to request a reset code. If you have not verified an email, contact the library.',
                          )
                        : words(
                            context,
                            'إذا كان البريد مرتبطاً بحساب موثّق، فقد يصلك رمز الاسترجاع. تحقّق من صندوق البريد والرسائل غير المرغوب فيها.',
                            'If this email belongs to a verified account, you may receive a reset code. Check your inbox and spam folder.',
                          ),
                    style: const TextStyle(color: AppColors.dark, fontSize: 15),
                  ),
                  const SizedBox(height: 18),
                  if (email == null) ...[
                    TextFormField(
                      key: const Key('reset-email'),
                      controller: _email,
                      enabled: !_busy,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      autocorrect: false,
                      enableSuggestions: false,
                      autofillHints: const [AutofillHints.email],
                      decoration: emailFieldDecoration(
                        words(context, 'البريد الإلكتروني', 'Email'),
                      ),
                      validator: (value) => validateEmailField(context, value),
                    ),
                    EmailInlineError(_error),
                    const SizedBox(height: 16),
                    EmailActionButton(
                      key: const Key('request-reset-code'),
                      label: words(context, 'طلب رمز التحقق', 'Request code'),
                      busy: _busy,
                      onPressed: _request,
                    ),
                  ] else ...[
                    Text(
                      email,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    EmailCodeField(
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
                      decoration: emailFieldDecoration(
                        words(context, 'كلمة المرور الجديدة', 'New password'),
                      ),
                      validator: (value) =>
                          (value?.length ?? 0) >= 8 &&
                              (value?.length ?? 0) <= 16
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
                      decoration: emailFieldDecoration(
                        words(context, 'تأكيد كلمة المرور', 'Confirm password'),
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
                    EmailInlineError(_error),
                    const SizedBox(height: 12),
                    EmailActionButton(
                      key: const Key('submit-reset-password'),
                      label: words(
                        context,
                        'تغيير كلمة المرور',
                        'Reset password',
                      ),
                      busy: _busy,
                      onPressed: _reset,
                    ),
                    TextButton(
                      onPressed: _busy ? null : () => _request(resend: true),
                      child: Text(
                        words(context, 'طلب رمز جديد', 'Request a new code'),
                      ),
                    ),
                    TextButton(
                      onPressed: _busy ? null : _changeEmail,
                      child: Text(
                        words(context, 'تغيير البريد', 'Change email'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
