import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/library_privacy_links.dart';
import 'package:library_app/core/widgets/premium_button.dart';
import 'package:library_app/features/auth/ui/login_screen.dart';
import 'package:library_app/features/auth/ui/register_screen.dart';
import 'package:library_app/features/profile/logic/locale_cubit.dart';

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
                  AppColors.scrimTop,
                  AppColors.scrimClear,
                  AppColors.scrimBottom,
                  AppColors.darkest,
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
                              backgroundColor: AppColors.lightestMuted,
                              foregroundColor: AppColors.darkest,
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
                            color: AppColors.lightest,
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
                        TextButton(
                          onPressed: () => openLibraryPrivacy(context),
                          child: Text(
                            Localizations.localeOf(context).languageCode == 'ar'
                                ? 'سياسة الخصوصية'
                                : 'Privacy policy',
                            style: const TextStyle(
                              color: AppColors.lightestMuted,
                              fontSize: 11,
                            ),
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
