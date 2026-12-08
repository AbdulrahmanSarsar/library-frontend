import 'package:flutter/material.dart';
import 'package:library_app/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_app/cubit/locale_cubit.dart';
import 'package:library_app/ui/log_in.dart';
import 'package:library_app/ui/sign_up.dart';

class WelcomePageScreen extends StatefulWidget {
  const WelcomePageScreen({super.key});
  @override
  State<WelcomePageScreen> createState() => _WelcomePageScreenState();
}

class _WelcomePageScreenState extends State<WelcomePageScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // استخدمنا أفتح درجة في صورتك للخلفية لتكون مريحة للعين
      backgroundColor: const Color(0xFFF2E4F3),
      appBar: AppBar(
        backgroundColor:
            Colors.transparent, // لجعل الشريط العلوي مندمجاً مع الخلفية
        elevation: 0,
        actions: [
          Center(
            child: Text(
              AppLocalizations.of(context)!.loginTitle,
              style: const TextStyle(
                color: Color(0xFF2E1A2E),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: ElevatedButton(
              onPressed: () => context.read<LocaleCubit>().toggleLanguage(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(
                  0xFFD2A7C8,
                ), // درجة ناعمة لزر اللغة
                foregroundColor: const Color(0xFF2E1A2E), // نص داكن
                elevation: 0,
              ),
              child: const Text('تغيير اللغة / Switch Language'),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(10.0),
          padding: const EdgeInsets.all(10.0),
          width: double.infinity,
          child: Column(
            children: [
              // ملاحظة: استخدام إطار مرن للصورة يمنع حدوث خطأ Overflow في الشاشات الصغيرة
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'asset/image/book.png',
                  width: 350,
                  height: 380,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    AppLocalizations.of(context)!.welcomeTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      // أغمق درجة في صورتك للعنوان الرئيسي (أفخم من الأسود الصريح)
                      color: Color(0xFF2E1A2E),
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    AppLocalizations.of(context)!.welcomeSubtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5, // مسافة مريحة بين السطور
                      // درجة متوسطة للنص الفرعي بدلاً من الرمادي الباهت
                      color: Color(0xFF563054),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),
              // الزر الأول (الأساسي): بلون غامق بارز
              SizedBox(
                width: 350,
                height: 60, // ارتفاع 60 أنسب بصرياً للأزرار من 80
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignUpScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7D4A78),
                    foregroundColor: const Color(0xFFF2E4F3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.createAccountBtn,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              // الزر الثاني (الثانوي): بلون أفتح أو إطار مميز لتمييزه عن الزر الأول
              SizedBox(
                width: 350,
                height: 60,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF563054),
                    side: const BorderSide(color: Color(0xFF7D4A78), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.haveAccountLoginBtn,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                AppLocalizations.of(context)!.termsAgreement,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  // استخدمنا لون متوسط مع شفافية (فلتر)
                  color: Color(0x99563054),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
