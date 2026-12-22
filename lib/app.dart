import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/core/router/main_layout.dart';
import 'package:library_app/features/auth/ui/session_gate.dart';
import 'package:library_app/features/basket/data/library_cart.dart';
import 'package:library_app/core/widgets/bouncy_scroll.dart';
import 'package:library_app/features/auth/ui/welcome_screen.dart';
import 'package:library_app/features/profile/logic/locale_cubit.dart';

/// الثيم واللغة وأول شاشة.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    LibraryApi.shared.onSessionExpired = _onSessionExpired;
  }

  void _onSessionExpired() {
    LibraryCart.shared.clear();
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomePageScreen()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    LibraryApi.shared.onSessionExpired = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocaleCubit(),
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            navigatorKey: _navigatorKey,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(),
            ),
            // ارتداد الحواف (rubber band) على كل الصفحات
            scrollBehavior: const BouncyScrollBehavior(),
            home: SessionGate(
              api: LibraryApi.shared,
              signedIn: const MainLayout(),
              signedOut: const WelcomePageScreen(),
            ),
          );
        },
      ),
    );
  }
}
