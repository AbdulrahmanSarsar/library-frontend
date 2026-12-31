import 'package:flutter/material.dart';

import '../../../core/network/email_api.dart';
import '../../../core/network/library_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/email_verification.dart';
import '../../../core/widgets/premium_card.dart';

class EmailSettingsScreen extends StatefulWidget {
  const EmailSettingsScreen({
    super.key,
    required this.email,
    required this.verified,
    this.api,
  });
  final String? email;
  final bool verified;
  final LibraryApi? api;
  @override
  State<EmailSettingsScreen> createState() => _EmailSettingsScreenState();
}

class _EmailSettingsScreenState extends State<EmailSettingsScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email ?? '');
  final _password = TextEditingController();
  final _code = TextEditingController();
  late String? _currentEmail = widget.email;
  late bool _verified = widget.verified;
  String? _requestedEmail;
  String? _error;
  bool _busy = false;
  EmailApi get _api => EmailApi(widget.api ?? LibraryApi.shared);

  Future<void> _request() async {
    if (_busy || _form.currentState?.validate() != true) return;
    final email = validatedEmail(_email.text);
    if (email == null) return;
    final language = apiLanguage(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.requestVerification(
        email: email,
        password: _password.text,
        language: language,
      );
      if (mounted) {
        setState(() {
          _requestedEmail = email;
          _password.clear();
          _code.clear();
        });
      }
    } on Exception catch (error) {
      if (mounted) {
        setState(
          () => _error = emailFailureMessage(
            context,
            error,
            requestingProfile: true,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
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
      await _api.confirmVerification(
        email: email,
        code: _code.text,
        language: language,
      );
      if (mounted) {
        setState(() {
          _currentEmail = email;
          _verified = true;
          _requestedEmail = null;
          _code.clear();
        });
      }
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

  void _returnToRequest() => setState(() {
    _requestedEmail = null;
    _error = null;
    _code.clear();
    _password.clear();
  });

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.darkest,
        title: Text(words(context, 'البريد الإلكتروني', 'Email address')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: PremiumCard(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    _verified ? Icons.verified_outlined : Icons.mail_outline,
                    color: AppColors.primary,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _verified
                          ? words(context, 'البريد موثّق', 'Email verified')
                          : words(
                              context,
                              'البريد غير موثّق',
                              'Email unverified',
                            ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.darkest,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_currentEmail != null)
                    Text(
                      _currentEmail!,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 12),
                  Text(
                    words(
                      context,
                      'وثّق بريدك الإلكتروني لتتمكن من استرجاع كلمة المرور. تغيير البريد يتطلب كلمة المرور الحالية والتأكد من ملكية البريد الجديد.',
                      'Verify your email to recover your password. Changing the address requires your current password and verification of the new email.',
                    ),
                    style: const TextStyle(color: AppColors.dark),
                  ),
                  const SizedBox(height: 16),
                  if (_requestedEmail == null) ...[
                    TextFormField(
                      key: const Key('profile-email'),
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
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('profile-current-password'),
                      controller: _password,
                      enabled: !_busy,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: emailFieldDecoration(
                        words(
                          context,
                          'كلمة المرور الحالية',
                          'Current password',
                        ),
                      ),
                      validator: (value) => (value?.isNotEmpty ?? false)
                          ? null
                          : words(
                              context,
                              'أدخل كلمة المرور.',
                              'Enter your password.',
                            ),
                    ),
                    EmailInlineError(_error),
                    const SizedBox(height: 12),
                    EmailActionButton(
                      key: const Key('request-email-code'),
                      label: words(
                        context,
                        'طلب رمز التوثيق',
                        'Request verification code',
                      ),
                      busy: _busy,
                      onPressed: _request,
                    ),
                  ] else ...[
                    Text(
                      words(
                        context,
                        'تم استلام طلب التوثيق. تحقّق من بريدك وأدخل الرمز لتأكيده.',
                        'Request accepted. Check your email and enter the code to verify it.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(_requestedEmail!, textDirection: TextDirection.ltr),
                    const SizedBox(height: 12),
                    EmailCodeField(
                      key: const Key('profile-email-code'),
                      controller: _code,
                      enabled: !_busy,
                    ),
                    EmailInlineError(_error),
                    const SizedBox(height: 12),
                    EmailActionButton(
                      key: const Key('confirm-email-code'),
                      label: words(context, 'تأكيد البريد', 'Verify email'),
                      busy: _busy,
                      onPressed: _confirm,
                    ),
                    TextButton(
                      onPressed: _busy ? null : _returnToRequest,
                      child: Text(
                        words(
                          context,
                          'تغيير البريد أو طلب رمز جديد',
                          'Change email or request a new code',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
