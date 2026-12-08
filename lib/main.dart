import 'package:flutter/material.dart';
//import 'package:maktaba/ui/bookdetails.dart';
//import 'package:maktaba/ui/classificationbooks.dart';
//import 'package:maktaba/ui/login.dart';
//import 'package:library_app/ui/returndatebuttomsheet.dart';
//import 'package:maktaba/ui/welcome-page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:library_app/l10n/app_localizations.dart';
import 'package:library_app/cubit/locale_cubit.dart';
import 'package:library_app/ui/welcome_screen.dart';
import 'package:library_app/core/widget/bouncy_scroll.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.

  /* return BlocProvider(
      create: (context) => CounterBloc(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)), */
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocaleCubit(), // <-- تشغيل المتحكم هنا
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
            home: const WelcomePageScreen(), // ضعي هنا اسم أول شاشة في تطبيقك
          );
        },
      ),
    );
  }
}
/* return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WelcomePageScreen(),
    ); */
