import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/core/network/whatsapp_api.dart';
import 'package:library_app/core/widgets/whatsapp_verification.dart';
import 'package:library_app/features/auth/ui/login_screen.dart';
import 'package:library_app/features/auth/ui/reset_password_screen.dart';
import 'package:library_app/features/profile/logic/locale_cubit.dart';
import 'package:library_app/features/profile/ui/profile_screen.dart';
import 'package:library_app/features/profile/ui/whatsapp_notifications_screen.dart';

http.Response _reply(int status, {Object? data, String? message}) {
  return http.Response.bytes(
    utf8.encode(
      jsonEncode({
        'success': status < 300,
        'data': data,
        if (message != null) 'message': message,
      }),
    ),
    status,
  );
}

const _base = 'https://library.test/api/v1';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, Finder finder, String value) async {
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('normalizes Syrian phone and verification digits', () {
    expect(normalizeLibraryPhone('٠٩٤٤ ١٢٧ ٧٨٨'), '+963944127788');
    expect(normalizeLibraryPhone('00963 944-127-788'), '+963944127788');
    expect(normalizeLibraryPhone('+963944127788'), '+963944127788');
    expect(normalizeLibraryPhone('+4412345678'), isNull);
    expect(normalizeLibraryPhone('invalid'), isNull);
    expect(asciiDigits('۱۲۳٤٥٦'), '123456');
  });

  test('WhatsApp API follows reset and consent contract', () async {
    final seen = <String>[];
    final library = LibraryApi(
      baseUrl: _base,
      client: MockClient((request) async {
        final path = request.url.path;
        final body = jsonDecode(request.body);
        seen.add('${request.method} $path');
        expect(request.headers['accept-language'], 'ar');
        if (path.endsWith('/auth/login')) {
          return _reply(200, data: {'token': 'test-session-token'});
        }
        if (path.endsWith('/auth/password/forgot')) {
          expect(request.headers['authorization'], isNull);
          expect(body, {'phone': '+963944127788'});
          return _reply(202);
        }
        if (path.endsWith('/auth/password/reset')) {
          expect(request.headers['authorization'], isNull);
          expect(body, {
            'phone': '+963944127788',
            'code': '012345',
            'password': 'newtest123',
            'password_confirmation': 'newtest123',
          });
          return _reply(200);
        }
        expect(request.headers['authorization'], 'Bearer test-session-token');
        if (path.endsWith('/whatsapp-notifications/request')) {
          expect(body, isEmpty);
          return _reply(202);
        }
        if (path.endsWith('/whatsapp-notifications/confirm')) {
          expect(body, {'code': '012345'});
          return _reply(200, data: {'whatsapp_notifications_enabled': true});
        }
        if (path.endsWith('/whatsapp-notifications')) {
          expect(body, {'enabled': false});
          return _reply(200, data: {'whatsapp_notifications_enabled': false});
        }
        throw StateError('Unexpected path: $path');
      }),
    );
    final whatsApp = WhatsAppApi(library);
    await whatsApp.requestPasswordReset('+963944127788', 'ar');
    await whatsApp.resetPassword(
      phone: '+963944127788',
      code: '012345',
      password: 'newtest123',
      passwordConfirmation: 'newtest123',
      language: 'ar',
    );
    expect(library.signedIn, isFalse);
    await library.authenticate('/auth/login', {}, 'ar');
    await whatsApp.requestOrderNotifications('ar');
    await whatsApp.confirmOrderNotifications('012345', 'ar');
    await whatsApp.disableOrderNotifications('ar');
    expect(seen, [
      'POST /api/v1/auth/password/forgot',
      'POST /api/v1/auth/password/reset',
      'POST /api/v1/auth/login',
      'POST /api/v1/profile/whatsapp-notifications/request',
      'POST /api/v1/profile/whatsapp-notifications/confirm',
      'PATCH /api/v1/profile/whatsapp-notifications',
    ]);
  });

  test(
    'password request cannot succeed with unexpected response status',
    () async {
      final library = LibraryApi(
        baseUrl: _base,
        client: MockClient((_) async => _reply(200)),
      );
      await expectLater(
        WhatsAppApi(library).requestPasswordReset('+963944127788', 'en'),
        throwsA(isA<ApiFailure>()),
      );
    },
  );

  test('preference change requires the server-confirmed value', () async {
    final library = LibraryApi(
      baseUrl: _base,
      client: MockClient((request) async {
        if (request.url.path.endsWith('/auth/login')) {
          return _reply(200, data: {'token': 'test-session-token'});
        }
        return _reply(200, data: {'whatsapp_notifications_enabled': false});
      }),
    );
    await library.authenticate('/auth/login', {}, 'en');
    await expectLater(
      WhatsAppApi(library).confirmOrderNotifications('012345', 'en'),
      throwsA(isA<FormatException>()),
    );
  });

  testWidgets(
    'forgot password opens from login and does not enumerate accounts',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var requestCount = 0;
      var resetCount = 0;
      final library = LibraryApi(
        baseUrl: _base,
        client: MockClient((request) async {
          expect(request.headers['accept-language'], 'en');
          expect(request.headers['authorization'], isNull);
          final body = jsonDecode(request.body);
          if (request.url.path.endsWith('/forgot')) {
            expect(body, {'phone': '+963944127788'});
            requestCount++;
            return _reply(202);
          }
          if (request.url.path.endsWith('/reset')) {
            resetCount++;
            expect(body['phone'], '+963944127788');
            expect(body['password'], 'newtest123');
            expect(body['password_confirmation'], 'newtest123');
            if (body['code'] == '999999') {
              return _reply(
                422,
                message: 'Never display private provider details',
              );
            }
            expect(body['code'], '012345');
            return _reply(200);
          }
          throw StateError('Unexpected request: ${request.url.path}');
        }),
      );
      await tester.pumpWidget(_app(LoginScreen(api: library)));
      await _tap(tester, find.text('Forgot password?'));
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      expect(requestCount, 0);
      await _enter(tester, find.byKey(const Key('reset-phone')), '0944127788');
      await _tap(tester, find.byKey(const Key('request-reset-code')));
      expect(requestCount, 1);
      expect(find.textContaining('If an account exists'), findsOneWidget);
      final code = find.descendant(
        of: find.byKey(const Key('reset-code')),
        matching: find.byType(TextFormField),
      );
      await _enter(tester, code, '999999');
      await _enter(
        tester,
        find.byKey(const Key('reset-password')),
        'newtest123',
      );
      await _enter(
        tester,
        find.byKey(const Key('reset-password-confirmation')),
        'different',
      );
      await _tap(tester, find.byKey(const Key('submit-reset-password')));
      expect(resetCount, 0);
      expect(find.text('Passwords do not match.'), findsOneWidget);

      await _enter(
        tester,
        find.byKey(const Key('reset-password-confirmation')),
        'newtest123',
      );
      await _tap(tester, find.byKey(const Key('submit-reset-password')));
      expect(resetCount, 1);
      expect(
        find.textContaining('The code is invalid or expired'),
        findsOneWidget,
      );
      expect(find.text('Never display private provider details'), findsNothing);
      expect(find.byType(ResetPasswordScreen), findsOneWidget);

      await _enter(tester, code, '۰۱۲۳۴۵');
      await _tap(tester, find.byKey(const Key('submit-reset-password')));
      expect(resetCount, 2);
      expect(find.byType(ResetPasswordScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.textContaining('Password reset complete'), findsOneWidget);
      expect(library.signedIn, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'disabled service is shown truthfully without claiming OTP sent',
    (tester) async {
      final library = LibraryApi(
        baseUrl: _base,
        client: MockClient((_) async => _reply(503)),
      );
      await tester.pumpWidget(
        _app(ResetPasswordScreen(api: library, initialPhone: '0944127788')),
      );
      await _tap(tester, find.byKey(const Key('request-reset-code')));
      expect(
        find.text('WhatsApp is temporarily unavailable. Try again later.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('reset-code')), findsNothing);
      expect(find.textContaining('If an account exists'), findsNothing);
    },
  );

  testWidgets(
    'profile consent requires explicit request and OTP; opt-out works',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      bool enabled = false;
      int requests = 0;
      int confirmations = 0;
      int disables = 0;
      final library = LibraryApi(
        baseUrl: _base,
        client: MockClient((request) async {
          final path = request.url.path;
          if (path.endsWith('/auth/login')) {
            return _reply(200, data: {'token': 'test-session-token'});
          }
          expect(request.headers['authorization'], 'Bearer test-session-token');
          if (path.endsWith('/auth/me')) {
            return _reply(
              200,
              data: {
                'name': 'Test reader',
                'phone': '+963944127788',
                'whatsapp_notifications_enabled': enabled,
              },
            );
          }
          if (path.endsWith('/orders')) {
            return http.Response.bytes(
              utf8.encode(
                jsonEncode({
                  'success': true,
                  'data': [],
                  'meta': {'last_page': 1},
                }),
              ),
              200,
            );
          }
          if (path.endsWith('/whatsapp-notifications/request')) {
            requests++;
            expect(jsonDecode(request.body), isEmpty);
            return _reply(202);
          }
          if (path.endsWith('/whatsapp-notifications/confirm')) {
            confirmations++;
            final code = jsonDecode(request.body)['code'];
            if (code == '999999') return _reply(422);
            expect(code, '012345');
            enabled = true;
            return _reply(200, data: {'whatsapp_notifications_enabled': true});
          }
          if (path.endsWith('/whatsapp-notifications')) {
            disables++;
            expect(jsonDecode(request.body), {'enabled': false});
            if (disables == 1) return _reply(503);
            enabled = false;
            return _reply(200, data: {'whatsapp_notifications_enabled': false});
          }
          throw StateError('Unexpected request: $path');
        }),
      );
      await library.authenticate('/auth/login', {}, 'en');
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => LocaleCubit(),
          child: _app(ProfileScreen(api: library)),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('WhatsApp order updates'));
      expect(find.byType(WhatsAppNotificationsScreen), findsOneWidget);
      expect(find.text('WhatsApp order updates disabled'), findsOneWidget);
      expect(requests, 0);
      await _tap(tester, find.byKey(const Key('request-whatsapp-consent')));
      expect(requests, 1);
      expect(enabled, isFalse);
      expect(find.text('WhatsApp order updates disabled'), findsOneWidget);
      final code = find.descendant(
        of: find.byKey(const Key('whatsapp-consent-code')),
        matching: find.byType(TextFormField),
      );
      await _enter(tester, code, '999999');
      await _tap(tester, find.byKey(const Key('confirm-whatsapp-consent')));
      expect(confirmations, 1);
      expect(enabled, isFalse);
      expect(
        find.textContaining('The code is invalid or expired'),
        findsOneWidget,
      );

      await _enter(tester, code, '012345');
      await _tap(tester, find.byKey(const Key('confirm-whatsapp-consent')));
      expect(confirmations, 2);
      expect(enabled, isTrue);
      expect(find.text('WhatsApp order updates enabled'), findsOneWidget);

      await _tap(tester, find.byKey(const Key('disable-whatsapp-updates')));
      expect(disables, 1);
      expect(enabled, isTrue);
      expect(find.text('WhatsApp order updates enabled'), findsOneWidget);
      expect(
        find.text('WhatsApp is temporarily unavailable. Try again later.'),
        findsOneWidget,
      );

      await _tap(tester, find.byKey(const Key('disable-whatsapp-updates')));
      expect(disables, 2);
      expect(enabled, isFalse);
      expect(find.text('WhatsApp order updates disabled'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('WhatsApp order updates'), findsOneWidget);
      expect(find.text('Disabled'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
