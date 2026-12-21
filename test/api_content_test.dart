import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/widgets/api_content.dart';

void main() {
  testWidgets('keeps one request across rebuilds and swaps loading for data', (
    tester,
  ) async {
    final pending = Completer<String>();
    int requests = 0;
    final page = MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ApiContent<String>(
          load: (language) {
            expect(language, 'en');
            requests++;
            return pending.future;
          },
          loading: const Text('loading-skeleton'),
          builder: (_, data, _) => Text(data),
        ),
      ),
    );
    await tester.pumpWidget(page);
    expect(find.text('loading-skeleton'), findsOneWidget);
    await tester.pump();
    expect(requests, 1);
    pending.complete('server data');
    await tester.pumpAndSettle();
    expect(find.text('server data'), findsOneWidget);
    expect(find.text('loading-skeleton'), findsNothing);
    expect(requests, 1);
  });
}
