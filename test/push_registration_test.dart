import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/core/notifications/push_registration.dart';

void main() {
  test('only registers an authorized, real token after sign in', () async {
    var signedIn = false;
    var allowed = false;
    var token = 'device-token';
    final calls = <String?>[];
    final auto = <bool>[];
    var permissionRequests = 0;
    final registration = PushRegistration(
      isSignedIn: () => signedIn,
      hasPermission: (request) async {
        if (request) permissionRequests++;
        return allowed;
      },
      setAutoInit: (enabled) async => auto.add(enabled),
      getToken: () async => token,
      deleteToken: () async {},
      sendToken: (token, _) async => calls.add(token),
    );
    await registration.start('ar');
    expect(calls, isEmpty);
    signedIn = true;
    await registration.start('ar');
    expect(calls, isEmpty);
    expect(auto.last, isFalse);
    allowed = true;
    await registration.sync('ar');
    expect(calls, ['device-token']);
    token = 'rotated-token';
    await registration.sync('ar');
    expect(calls.last, 'rotated-token');
    expect(permissionRequests, 1);
    allowed = false;
    await registration.sync('ar');
    expect(calls.last, isNull);
    expect(auto.last, isFalse);
  });

  test(
    'sign out invalidates the token while registration is pending',
    () async {
      final entered = Completer<void>();
      final token = Completer<String?>();
      final calls = <String?>[];
      final auto = <bool>[];
      var deleted = false;
      final registration = PushRegistration(
        isSignedIn: () => true,
        hasPermission: (_) async => true,
        setAutoInit: (enabled) async => auto.add(enabled),
        getToken: () {
          entered.complete();
          return token.future;
        },
        deleteToken: () async {
          deleted = true;
        },
        sendToken: (token, _) async => calls.add(token),
      );
      final started = registration.start('ar');
      await entered.future;
      final stopped = registration.stop();
      token.complete('stale-token');
      await started;
      await stopped;
      expect(calls, isEmpty);
      expect(auto, [true, false]);
      expect(deleted, isTrue);
    },
  );

  test('registration failures are retried without blocking the app', () async {
    var attempts = 0;
    final registration = PushRegistration(
      isSignedIn: () => true,
      hasPermission: (_) async => true,
      setAutoInit: (_) async {},
      getToken: () async => 'real-token',
      deleteToken: () async {},
      sendToken: (_, _) async {
        if (++attempts == 1) throw Exception('temporary network failure');
      },
    );
    await registration.start('ar');
    await registration.sync('ar');
    expect(attempts, 2);
  });
  test(
    'confirmed signed-out launch removes persisted native registration',
    () async {
      final auto = <bool>[];
      var removed = false;
      final registration = PushRegistration(
        isSignedIn: () => false,
        hasPermission: (_) async => true,
        setAutoInit: (enabled) async => auto.add(enabled),
        getToken: () async => 'not-used',
        deleteToken: () async {
          removed = true;
        },
        sendToken: (_, _) async => fail('signed-out should not register'),
      );
      await registration.stop(force: true);
      expect(auto, [false]);
      expect(removed, isTrue);
    },
  );
}
