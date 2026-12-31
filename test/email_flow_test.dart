import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/network/email_api.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/core/widgets/email_verification.dart';
import 'package:library_app/features/auth/ui/login_screen.dart';
import 'package:library_app/features/auth/ui/register_screen.dart';
import 'package:library_app/features/auth/ui/reset_password_screen.dart';
import 'package:library_app/features/profile/logic/locale_cubit.dart';
import 'package:library_app/features/profile/ui/email_settings_screen.dart';
import 'package:library_app/features/profile/ui/profile_screen.dart';

http.Response reply(int status, {Object? data, Map<String, dynamic>? meta}) =>
    http.Response.bytes(
      utf8.encode(
        jsonEncode({
          'success': status < 300,
          'data': data,
          if (meta != null) 'meta': meta,
        }),
      ),
      status,
    );

LibraryApi apiWith(Future<http.Response> Function(http.Request) handle) =>
    LibraryApi(
      baseUrl: 'https://library.test/api/v1',
      client: MockClient(handle),
    );

Widget app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> enter(WidgetTester tester, Finder finder, String value) async {
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('email validation and mutation response confirmation', () async {
    expect(validatedEmail(' reader@example.com '), 'reader@example.com');
    expect(validatedEmail('reader example.com'), isNull);
    final api = apiWith((r) async {
      if (r.url.path.endsWith('/login')) {
        return reply(200, data: {'token': 'test-session'});
      }
      expect(r.headers['authorization'], 'Bearer test-session');
      expect(jsonDecode(r.body), {
        'email': 'reader@example.com',
        'code': '012345',
      });
      return reply(
        200,
        data: {'email': 'reader@example.com', 'email_verified': false},
      );
    });
    await api.authenticate('/auth/login', {}, 'en');
    await expectLater(
      EmailApi(api).confirmVerification(
        email: 'reader@example.com',
        code: '012345',
        language: 'en',
      ),
      throwsA(isA<FormatException>()),
    );
  });

  testWidgets(
    'registration requires email and sends phone credentials with email',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var calls = 0;
      final api = apiWith((r) async {
        calls++;
        expect(r.url.path, '/api/v1/auth/register');
        expect(jsonDecode(r.body), {
          'name': 'Reader',
          'phone': '0944127788',
          'email': 'reader@example.com',
          'password': 'testpass1',
          'password_confirmation': 'testpass1',
          'locale': 'en',
        });
        return reply(422); // A failed test response keeps the screen open.
      });
      await tester.pumpWidget(app(SignUpScreen(api: api)));
      final fields = find.byType(TextFormField);
      await enter(tester, fields.at(0), 'Reader');
      await enter(tester, fields.at(1), '0944127788');
      await enter(tester, fields.at(3), 'testpass1');
      await enter(tester, fields.at(4), 'testpass1');
      await tap(
        tester,
        find.text(
          AppLocalizations.of(tester.element(find.byType(SignUpScreen)))!
              .registerBtn,
        ),
      );
      expect(calls, 0);
      expect(find.text('Enter a valid email.'), findsOneWidget);
      await enter(
        tester,
        find.byKey(const Key('register-email')),
        'reader@example.com',
      );
      await tap(
        tester,
        find.text(
          AppLocalizations.of(tester.element(find.byType(SignUpScreen)))!
              .registerBtn,
        ),
      );
      expect(calls, 1);
    },
  );

  testWidgets(
    'password recovery from login uses generic email request and verifies code',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var requests = 0;
      var resets = 0;
      final api = apiWith((r) async {
        expect(r.headers['authorization'], isNull);
        final body = jsonDecode(r.body);
        if (r.url.path.endsWith('/forgot')) {
          requests++;
          expect(body, {'email': 'reader@example.com'});
          return reply(202);
        }
        resets++;
        expect(r.url.path, '/api/v1/auth/password/reset');
        expect(body['email'], 'reader@example.com');
        expect(body['password'], 'newpass123');
        expect(body['password_confirmation'], 'newpass123');
        return reply(body['code'] == '012345' ? 200 : 422);
      });
      await tester.pumpWidget(app(LoginScreen(api: api)));
      await tap(tester, find.text('Forgot password?'));
      expect(requests, 0);
      await enter(
        tester,
        find.byKey(const Key('reset-email')),
        'reader@example.com',
      );
      await tap(tester, find.byKey(const Key('request-reset-code')));
      expect(requests, 1);
      expect(
        find.textContaining('If this email belongs to a verified account'),
        findsOneWidget,
      );
      final code = find.descendant(
        of: find.byKey(const Key('reset-code')),
        matching: find.byType(TextFormField),
      );
      await enter(tester, code, '999999');
      await enter(
        tester,
        find.byKey(const Key('reset-password')),
        'newpass123',
      );
      await enter(
        tester,
        find.byKey(const Key('reset-password-confirmation')),
        'newpass123',
      );
      await tap(tester, find.byKey(const Key('submit-reset-password')));
      expect(resets, 1);
      expect(find.textContaining('Could not verify the code'), findsOneWidget);
      await enter(tester, code, '۰۱۲۳۴۵');
      await tap(tester, find.byKey(const Key('submit-reset-password')));
      expect(resets, 2);
      expect(find.byType(ResetPasswordScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.textContaining('Password reset complete'), findsOneWidget);
    },
  );

  testWidgets('unavailable email service does not show OTP delivery', (
    tester,
  ) async {
    final api = apiWith((_) async => reply(503));
    await tester.pumpWidget(app(ResetPasswordScreen(api: api)));
    await enter(
      tester,
      find.byKey(const Key('reset-email')),
      'reader@example.com',
    );
    await tap(tester, find.byKey(const Key('request-reset-code')));
    expect(
      find.text('Email service is temporarily unavailable.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('reset-code')), findsNothing);
  });

  testWidgets(
    'existing reader adds and verifies email through profile using current password',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      String? email;
      bool verified = false;
      var requests = 0;
      var confirms = 0;
      final api = apiWith((r) async {
        if (r.url.path.endsWith('/login')) {
          return reply(200, data: {'token': 'test-session'});
        }
        expect(r.headers['authorization'], 'Bearer test-session');
        if (r.url.path.endsWith('/auth/me')) {
          return reply(
            200,
            data: {
              'name': 'Reader',
              'phone': '0944127788',
              'email': email,
              'email_verified': verified,
            },
          );
        }
        if (r.url.path.endsWith('/orders')) {
          return reply(200, data: [], meta: {'last_page': 1});
        }
        final body = jsonDecode(r.body);
        if (r.url.path.endsWith('/profile/email/request')) {
          requests++;
          expect(body, {
            'email': 'reader@example.com',
            'password': 'currentpass',
          });
          return reply(202);
        }
        confirms++;
        expect(r.url.path, '/api/v1/profile/email/confirm');
        expect(body['email'], 'reader@example.com');
        if (body['code'] != '012345') return reply(422);
        email = body['email'] as String;
        verified = true;
        return reply(200, data: {'email': email, 'email_verified': verified});
      });
      await api.authenticate('/auth/login', {}, 'en');
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => LocaleCubit(),
          child: app(ProfileScreen(api: api)),
        ),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('Email address'));
      expect(find.byType(EmailSettingsScreen), findsOneWidget);
      expect(find.text('Email unverified'), findsOneWidget);
      await enter(
        tester,
        find.byKey(const Key('profile-email')),
        'reader@example.com',
      );
      await enter(
        tester,
        find.byKey(const Key('profile-current-password')),
        'currentpass',
      );
      await tap(tester, find.byKey(const Key('request-email-code')));
      expect(requests, 1);
      expect(verified, isFalse);
      final code = find.descendant(
        of: find.byKey(const Key('profile-email-code')),
        matching: find.byType(TextFormField),
      );
      await enter(tester, code, '999999');
      await tap(tester, find.byKey(const Key('confirm-email-code')));
      expect(confirms, 1);
      expect(find.text('Email unverified'), findsOneWidget);
      await enter(tester, code, '012345');
      await tap(tester, find.byKey(const Key('confirm-email-code')));
      expect(confirms, 2);
      expect(find.text('Email verified'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.textContaining('reader@example.com • Verified'),
        findsOneWidget,
      );
    },
  );
}
