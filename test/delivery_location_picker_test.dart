import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/features/checkout/ui/checkout_screen.dart';
import 'package:library_app/features/checkout/ui/delivery_location_picker.dart';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

String _address(WidgetTester tester) => tester
    .widget<TextFormField>(find.byKey(DeliveryLocationPicker.addressKey))
    .controller!
    .text;

Future<void> _save(WidgetTester tester) async {
  final save = find.byKey(DeliveryLocationPicker.saveKey);
  await tester.ensureVisible(save);
  await tester.tap(save);
  await tester.pump();
}

void main() {
  testWidgets('checkout Change chooses and saves a real map point', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    LatLng? lookedUp;
    DeliveryLocation? previousSelection;
    final checkout = CheckoutScreen(
      totalBooks: 1,
      totalPrice: 1200,
      dates: const {},
      locationPickerBuilder: (previous) {
        previousSelection = previous;
        return DeliveryLocationPicker(
          initialLocation: previous,
          mapTileLayer: const SizedBox.expand(
            child: ColoredBox(color: Colors.white),
          ),
          addressResolver: (point, language) async {
            lookedUp = point;
            expect(language, 'en');
            return 'Map address, Damascus';
          },
        );
      },
    );
    await tester.pumpWidget(_app(checkout));
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();

    expect(previousSelection, isNull);
    expect(find.byKey(DeliveryLocationPicker.markerKey), findsNothing);
    expect(find.byKey(DeliveryLocationPicker.mapKey), findsOneWidget);

    await tester.tap(find.byKey(DeliveryLocationPicker.mapKey));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    expect(lookedUp, isNotNull);
    expect(lookedUp!.latitude, closeTo(33.5138, 0.02));
    expect(lookedUp!.longitude, closeTo(36.2765, 0.02));
    expect(find.byKey(DeliveryLocationPicker.markerKey), findsOneWidget);
    expect(_address(tester), 'Map address, Damascus');

    await tester.enterText(
      find.byKey(DeliveryLocationPicker.addressKey),
      'Map address, Damascus, floor 2',
    );
    await _save(tester);
    await tester.pumpAndSettle();
    expect(find.text('Map address, Damascus, floor 2'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Reopening retains the exact chosen pin and edited address.
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    expect(previousSelection!.address, 'Map address, Damascus, floor 2');
    expect(previousSelection!.latitude, lookedUp!.latitude);
    expect(previousSelection!.longitude, lookedUp!.longitude);
    expect(_address(tester), previousSelection!.address);
    expect(find.byKey(DeliveryLocationPicker.markerKey), findsOneWidget);
  });

  testWidgets(
    'requires a pin and does not invent an address when unavailable',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _app(
          DeliveryLocationPicker(
            mapTileLayer: const SizedBox.expand(
              child: ColoredBox(color: Colors.white),
            ),
            addressResolver: (_, _) async => null,
          ),
        ),
      );
      await _save(tester);
      expect(
        find.text('Choose a delivery point on the map first.'),
        findsOneWidget,
      );
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(DeliveryLocationPicker.mapKey));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      expect(_address(tester), '');
      expect(find.textContaining('No address was found.'), findsOneWidget);
      await _save(tester);
      expect(find.text('Enter a delivery address.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ignores a stale lookup and preserves an address typed by the reader',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final pending = <Completer<String?>>[];
      await tester.pumpWidget(
        _app(
          DeliveryLocationPicker(
            mapTileLayer: const SizedBox.expand(
              child: ColoredBox(color: Colors.white),
            ),
            addressResolver: (_, _) {
              final result = Completer<String?>();
              pending.add(result);
              return result.future;
            },
          ),
        ),
      );
      final map = find.byKey(DeliveryLocationPicker.mapKey);
      final center = tester.getCenter(map);
      await tester.tapAt(center - const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 800));
      expect(pending.length, 1);
      await tester.tapAt(center + const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 800));
      expect(pending.length, 1);
      await tester.enterText(
        find.byKey(DeliveryLocationPicker.addressKey),
        'Manually written address',
      );
      pending.first.complete('Wrong, previous street');
      await tester.pump();
      expect(_address(tester), 'Manually written address');
      await tester.pump(const Duration(milliseconds: 800));
      expect(pending.length, 2);
      pending.last.complete('Second street');
      await tester.pump();
      expect(_address(tester), 'Manually written address');
      expect(tester.takeException(), isNull);
    },
  );
}
