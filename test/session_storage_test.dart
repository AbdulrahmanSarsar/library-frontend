import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/network/endpoints.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/features/auth/ui/session_gate.dart';

const base = 'https://library.test/api/v1';
const key = 'library.session.token:$base';
const storage = FlutterSecureStorage();

http.Response response(Object data, [int status = 200]) =>
    http.Response(jsonEncode(data), status);
http.Response member() => response({
  'success': true,
  'data': {'id': 42, 'name': 'Reader'},
});
http.Response authenticated() => response({
  'success': true,
  'data': {'token': 'session-token'},
});

LibraryApi client(Future<http.Response> Function(http.Request) handler) =>
    LibraryApi(baseUrl: base, client: MockClient(handler), storage: storage);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  for (final endpoint in [Endpoints.login, Endpoints.register]) {
    test(
      'saves only the token and restores a fresh client after $endpoint',
      () async {
        final original = client((request) async {
          expect(request.url.path, '/api/v1$endpoint');
          return authenticated();
        });
        await original.authenticate(endpoint, {'password': 'not stored'}, 'ar');
        final saved = await storage.readAll();
        expect(saved, {key: 'session-token'});

        final restarted = client((request) async {
          expect(request.url.path, '/api/v1${Endpoints.me}');
          expect(request.headers['authorization'], 'Bearer session-token');
          return member();
        });
        expect(restarted.signedIn, false);
        expect(await restarted.restoreSession('ar'), true);
        expect(restarted.signedIn, true);
      },
    );
  }

  test('no token means no authenticated network request', () async {
    final api = client((_) async => throw StateError('Unexpected request'));
    expect(await api.restoreSession('ar'), false);
  });

  test('HTTP 401 including non-JSON deletes the token on startup', () async {
    await storage.write(key: key, value: 'expired');
    final api = client((_) async => http.Response('Unauthorized', 401));
    expect(await api.restoreSession('ar'), false);
    expect(api.signedIn, false);
    expect(await storage.read(key: key), isNull);
  });

  test(
    'temporarily unavailable server retains the saved token for retry',
    () async {
      await storage.write(key: key, value: 'valid');
      var calls = 0;
      final api = client((_) async {
        if (++calls == 1) throw http.ClientException('Offline');
        if (calls == 2) return response({'success': false}, 503);
        return member();
      });
      await expectLater(
        api.restoreSession('ar'),
        throwsA(isA<http.ClientException>()),
      );
      expect(await storage.read(key: key), 'valid');
      expect(api.signedIn, false);
      await expectLater(api.restoreSession('ar'), throwsA(isA<ApiFailure>()));
      expect(await storage.read(key: key), 'valid');
      expect(await api.restoreSession('ar'), true);
    },
  );

  for (final offline in [false, true]) {
    test('logout forgets the token (offline: $offline)', () async {
      var logoutCalls = 0;
      final api = client((request) async {
        if (request.url.path.endsWith(Endpoints.login)) return authenticated();
        expect(request.url.path, '/api/v1${Endpoints.logout}');
        expect(request.headers['authorization'], 'Bearer session-token');
        logoutCalls++;
        if (offline) throw http.ClientException('Offline');
        return response({'success': true});
      });
      await api.authenticate(Endpoints.login, {}, 'ar');
      await api.logout('ar');
      expect(logoutCalls, 1);
      expect(api.signedIn, false);
      expect(await storage.read(key: key), isNull);
      expect(await api.restoreSession('ar'), false);
    });
  }

  test('a rejected active session clears token and notifies the app', () async {
    await storage.write(key: key, value: 'session-token');
    var calls = 0;
    final api = client(
      (_) async => ++calls == 1
          ? member()
          : response({'success': false, 'message': 'Expired'}, 401),
    );
    var events = 0;
    api.onSessionExpired = () => events++;
    expect(await api.restoreSession('ar'), true);
    await expectLater(api.me('ar'), throwsA(isA<ApiFailure>()));
    expect(events, 1);
    expect(await storage.read(key: key), isNull);
  });

  for (final hasToken in [false, true]) {
    testWidgets(
      'startup chooses the correct existing screen (token: $hasToken)',
      (tester) async {
        if (hasToken) await storage.write(key: key, value: 'session-token');
        final api = client((_) async => member());
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SessionGate(
              api: api,
              signedIn: const Text('Home'),
              signedOut: const Text('Welcome'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(hasToken ? 'Home' : 'Welcome'), findsOneWidget);
        expect(find.text(hasToken ? 'Welcome' : 'Home'), findsNothing);
      },
    );
  }
}
