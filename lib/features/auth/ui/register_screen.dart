import 'package:library_app/core/widgets/library_privacy_links.dart';
import 'package:flutter/material.dart';

import '../../../core/network/library_api.dart';
import '../../../core/network/endpoints.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/email_verification.dart';

import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/router/main_layout.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';
import 'package:library_app/features/auth/ui/login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.api});

  final LibraryApi? api;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool _busy = false;
  Future<void> _register() async {
    if (_busy || formState.currentState?.validate() != true) return;
    final language = apiLanguage(context);
    setState(() => _busy = true);
    try {
      await (widget.api ?? LibraryApi.shared).authenticate(Endpoints.register, {
        'name': usernameController.text.trim(),
        'phone': phoneController.text.trim(),
        'email': validatedEmail(emailController.text)!,
        'password': passwordController.text,
        'password_confirmation': confirmPasswordController.text,
        'locale': language,
      }, language);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const MainLayout()),
        (_) => false,
      );
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is ApiFailure
                  ? e.message
                  : words(context, 'تعذّر إنشاء الحساب', 'Could not register'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  final GlobalKey<FormState> formState = GlobalKey<FormState>();

  final usernameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.lightest,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // زر الرجوع
              Container(
                width: 45,
                height: 45,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                t.registerTitle,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkest,
                ),
              ),
              const SizedBox(height: 20),
              Form(
                key: formState,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. الاسم الكامل
                    Text(
                      t.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: usernameController,
                      validator: (value) =>
                          (value == null || value.isEmpty) ? "Required" : null,
                      decoration: _inputDecoration(
                        hint: "Sara Al-Ahmad",
                        suffixIcon: const Icon(
                          Icons.person_outline,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2. رقم الموبايل
                    Text(
                      t.mobileNumber,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (value) =>
                          (value == null || value.isEmpty) ? "Required" : null,
                      decoration: _inputDecoration(
                        hint: "0944 127 788",
                        suffixIcon: const Icon(
                          Icons.phone,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    Text(
                      words(context, 'البريد الإلكتروني', 'Email address'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('register-email'),
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      enableSuggestions: false,
                      validator: (value) => validateEmailField(context, value),
                      decoration: _inputDecoration(
                        hint: 'reader@example.com',
                        suffixIcon: const Icon(
                          Icons.mail_outline,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      words(
                        context,
                        'وثّق بريدك من الملف الشخصي لاستخدامه في استرجاع كلمة المرور.',
                        'Verify your email in Profile to use password recovery.',
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3. كلمة المرور
                    Text(
                      t.password,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      validator: (value) =>
                          (value == null || value.isEmpty) ? "Required" : null,
                      decoration: _inputDecoration(
                        hint: "••••••••",
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() => obscurePassword = !obscurePassword);
                          },
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4. تأكيد كلمة المرور
                    Text(
                      t.confirmPassword,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: confirmPasswordController,
                      obscureText: obscureConfirmPassword,
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Required";
                        if (value != passwordController.text) {
                          return "Passwords do not match";
                        }
                        return null;
                      },
                      decoration: _inputDecoration(
                        hint: "••••••••",
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(
                              () => obscureConfirmPassword =
                                  !obscureConfirmPassword,
                            );
                          },
                          icon: Icon(
                            obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // زر إنشاء الحساب
                    PremiumButton(text: t.registerBtn, onTap: _register),
                    TextButton(
                      onPressed: () => openLibraryPrivacy(context),
                      child: Text(
                        words(context, 'سياسة الخصوصية', 'Privacy policy'),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // الانتقال لتسجيل الدخول لمن لديه حساب
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          t.alreadyHaveAccount,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.dark,
                            fontSize: 14,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                          child: Text(
                            t.loginBtn,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required Widget suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.hint),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
