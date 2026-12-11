import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/widgets/bouncy_scroll.dart';
import 'package:library_app/features/auth/ui/welcome_screen.dart';
import 'package:library_app/features/profile/logic/locale_cubit.dart';

/// الثيم واللغة وأول شاشة.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocaleCubit(),
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(),
            ),
            // ارتداد الحواف (rubber band) على كل الصفحات
            scrollBehavior: const BouncyScrollBehavior(),
            home: const WelcomePageScreen(),
          );
        },
      ),
    );
  }
}
