import 'dart:async';

import 'package:flutter/material.dart';
import 'package:library_app/core/network/library_api.dart';
import 'package:library_app/core/notifications/device_push.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/api_content.dart';
import 'package:library_app/core/widgets/app_state_view.dart';
import 'package:library_app/core/widgets/list_cards_skeleton.dart';

/// Checks the saved session before displaying either existing screen.
class SessionGate extends StatefulWidget {
  const SessionGate({
    super.key,
    required this.api,
    required this.signedIn,
    required this.signedOut,
  });

  final LibraryApi api;
  final Widget signedIn;
  final Widget signedOut;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  Future<bool>? _session;
  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _language = apiLanguage(context);
    _session ??= _restoreSession(_language!);
  }

  Future<bool> _restoreSession(String language) async {
    final signedIn = await widget.api.restoreSession(language);
    if (!signedIn) {
      // An invalid or missing saved auth session must not retain a device
      // registration belonging to the previous reader.
      final push = DevicePush.shared;
      if (push != null) unawaited(push.registration.stop(force: true));
    }
    return signedIn;
  }

  void _retry() {
    final session = _restoreSession(_language!);
    setState(() {
      _session = session;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _session,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.lightest,
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: ListCardsSkeleton(),
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.lightest,
            body: SafeArea(
              child: AppStateView.error(
                context,
                subtitle: words(
                  context,
                  'تعذّر التحقق من جلسة تسجيل الدخول. أعد المحاولة.',
                  'Could not verify your sign-in session. Please retry.',
                ),
                onRetry: _retry,
              ),
            ),
          );
        }
        return snapshot.data == true ? widget.signedIn : widget.signedOut;
      },
    );
  }
}
