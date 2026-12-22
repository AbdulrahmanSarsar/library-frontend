import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/features/search/ui/search_screen.dart';
import 'package:library_app/features/search/ui/search_skeleton.dart';

void main() {
  testWidgets('short query opened from home shows localized validation', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SearchScreen(initialQuery: 'ب'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('اكتب حرفين على الأقل.'), findsOneWidget);
    expect(find.byType(SearchSkeleton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short search submission and clear do not call the API', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SearchScreen(),
      ),
    );
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    await tester.enterText(field, ' a ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Enter at least two characters.'), findsOneWidget);
    expect(find.byType(SearchSkeleton), findsNothing);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Enter at least two characters.'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
