import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_app/core/widget/premium_button.dart';
import 'package:library_app/cubit/locale_cubit.dart';
import 'package:library_app/l10n/app_localizations.dart';
import 'package:library_app/ui/log_in.dart';
import 'package:library_app/ui/sign_up.dart';

class WelcomePageScreen extends StatelessWidget {
  const WelcomePageScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // الطبقة ١: الصورة على كل الشاشة
          Image.asset('asset/image/welcome_bg.jpg', fit: BoxFit.cover),

          // الطبقة ٢: تعتيم متدرج من تحت لحتى ينقرأ الكلام
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x332E1A2E),
                  Color(0x002E1A2E),
                  Color(0xE62E1A2E),
                  Color(0xFF2E1A2E),
                ],
                stops: [0, 0.35, 0.68, 1],
              ),
            ),
          ),

          // الطبقة ٣: المحتوى
          SafeArea(
            // بيتمرّر إذا الشاشة قصيرة، وإلا بيملا الارتفاع كله
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () =>
                                context.read<LocaleCubit>().toggleLanguage(),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0x99F2E4F3),
                              foregroundColor: const Color(0xFF2E1A2E),
                            ),
                            child: const Text('تغيير اللغة / Switch Language'),
                          ),
                        ),
                        const Spacer(), // بيزق كل شي بعده لتحت
                        Text(
                          t.welcomeTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t.welcomeSubtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFF2E4F3),
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 28),
                        PremiumButton(
                          text: t.createAccountBtn,
                          onTap: () => _open(context, const SignUpScreen()),
                        ),
                        const SizedBox(height: 14),
                        PremiumButton(
                          text: t.haveAccountLoginBtn,
                          outlined: true,
                          onTap: () => _open(context, const LoginScreen()),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t.termsAgreement,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0x99F2E4F3),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
