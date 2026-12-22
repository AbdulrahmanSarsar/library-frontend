import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/api_content.dart';

/// The exact point picked by the reader and the address they reviewed.
class DeliveryLocation {
  const DeliveryLocation({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String address;
  final double latitude;
  final double longitude;
}

typedef AddressResolver = Future<String?> Function(
  LatLng point,
  String language,
);

/// Uses the OS geocoder only for a point explicitly selected by the reader.
/// No device-location permission or separate API key is needed.
Future<String?> resolveDeliveryAddress(LatLng point, String language) async {
  if (kIsWeb ||
      !const [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ].contains(defaultTargetPlatform)) {
    return null;
  }
  final geocoding = Geocoding(
    locale: language == 'ar' ? const Locale('ar', 'SY') : const Locale('en'),
  );
  if (!await geocoding.isPresent()) return null;
  final places = await geocoding.placemarkFromCoordinates(
    point.latitude,
    point.longitude,
  );
  if (places.isEmpty) return null;

  final place = places.first;
  final parts = <String>{};
  for (final part in [
    place.street,
    place.subLocality,
    place.locality,
    place.administrativeArea,
    place.country,
  ]) {
    final value = part?.trim();
    if (value != null && value.isNotEmpty) parts.add(value);
  }
  return parts.isEmpty ? null : parts.join(language == 'ar' ? '، ' : ', ');
}

enum _LookupState { idle, pending, unavailable, resolved }

class DeliveryLocationPicker extends StatefulWidget {
  const DeliveryLocationPicker({
    super.key,
    this.initialLocation,
    this.addressResolver = resolveDeliveryAddress,
    this.mapTileLayer,
  });

  final DeliveryLocation? initialLocation;
  final AddressResolver addressResolver;

  /// Injected by tests so they do not request live map tiles.
  final Widget? mapTileLayer;

  static const mapKey = ValueKey('delivery-location-map');
  static const addressKey = ValueKey('delivery-location-address');
  static const saveKey = ValueKey('delivery-location-save');
  static const markerKey = ValueKey('delivery-location-pin');

  @override
  State<DeliveryLocationPicker> createState() => _DeliveryLocationPickerState();
}

class _DeliveryLocationPickerState extends State<DeliveryLocationPicker> {
  static const _damascus = LatLng(33.5138, 36.2765);
  static const _tileUrl = String.fromEnvironment(
    'LIBRARY_MAP_TILE_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );
  static const _tileCredit = String.fromEnvironment(
    'LIBRARY_MAP_ATTRIBUTION',
    defaultValue:
        '© OpenStreetMap contributors · ODbL\nopenstreetmap.org/copyright',
  );

  final _form = GlobalKey<FormState>();
  late final TextEditingController _address;
  late final Widget _mapTiles;
  final _resetTiles = StreamController<void>.broadcast();
  bool _mapTileError = false;
  LatLng? _selectedPoint;
  Timer? _debounce;
  int _selection = 0;
  int _addressRevision = 0;
  bool _inFlight = false;
  String _language = 'ar';
  _LookupState _lookupState = _LookupState.idle;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialLocation;
    _address = TextEditingController(text: initial?.address ?? '');
    // Reuse the same tile provider while the pin/address state changes.
    // NetworkTileProvider in flutter_map caches tiles using HTTP cache headers.
    _mapTiles =
        widget.mapTileLayer ??
        TileLayer(
          urlTemplate: _tileUrl,
          userAgentPackageName: 'com.library.library_app',
          maxNativeZoom: 19,
          keepBuffer: 1,
          panBuffer: 0,
          reset: _resetTiles.stream,
          evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
          errorTileCallback: (_, _, _) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && !_mapTileError) {
                setState(() => _mapTileError = true);
              }
            });
          },
        );
    if (initial != null) {
      _selectedPoint = LatLng(initial.latitude, initial.longitude);
    }
  }

  void _choosePoint(LatLng point) {
    if (!point.latitude.isFinite ||
        !point.longitude.isFinite ||
        point.latitude.abs() > 90 ||
        point.longitude.abs() > 180) {
      return;
    }
    _debounce?.cancel();
    _selection++;
    _addressRevision++;
    // Never keep the old address after moving the pin to a different point.
    _address.clear();
    setState(() {
      _selectedPoint = point;
      _lookupState = _LookupState.pending;
    });
    _language = apiLanguage(context);
    _scheduleLookup();
  }

  void _scheduleLookup() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 750), _lookupAddress);
  }

  Future<void> _lookupAddress() async {
    final point = _selectedPoint;
    if (point == null || _inFlight || !mounted) return;
    _inFlight = true;
    final selection = _selection;
    final revision = _addressRevision;
    String? result;
    try {
      result = await widget
          .addressResolver(point, _language)
          .timeout(const Duration(seconds: 8));
    } on Exception {
      // Geocoding coverage varies; the reader can write a delivery address.
    }
    _inFlight = false;
    if (!mounted) return;
    if (selection != _selection) {
      // A newer tap superseded this result. Do not put the old address
      // under a new marker or start parallel geocoding calls.
      _scheduleLookup();
      return;
    }
    final resolved = result?.trim() ?? '';
    if (resolved.isNotEmpty &&
        revision == _addressRevision &&
        _address.text.trim().isEmpty) {
      // Don't overwrite an address the reader typed while waiting.
      _address.text = String.fromCharCodes(resolved.runes.take(255));
    }
    setState(() {
      _lookupState = resolved.isEmpty
          ? _LookupState.unavailable
          : _LookupState.resolved;
    });
  }

  void _save() {
    final point = _selectedPoint;
    if (point == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            words(
              context,
              'اختَر نقطة التسليم على الخريطة أولاً.',
              'Choose a delivery point on the map first.',
            ),
          ),
        ),
      );
      return;
    }
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      DeliveryLocation(
        address: _address.text.trim(),
        latitude: point.latitude,
        longitude: point.longitude,
      ),
    );
  }

  String _statusText(BuildContext context) {
    switch (_lookupState) {
      case _LookupState.pending:
        return words(
          context,
          'جارٍ البحث عن العنوان…',
          'Looking up the address…',
        );
      case _LookupState.unavailable:
        return words(
          context,
          'لم نستطع تحديد اسم العنوان. يمكنك كتابته مع بقاء النقطة المحددة.',
          'No address was found. Enter it yourself; your map pin is kept.',
        );
      case _LookupState.resolved:
        return words(
          context,
          'راجع العنوان وأضف تفاصيل المبنى أو الطابق إن لزم.',
          'Review the address and add building or floor details if needed.',
        );
      case _LookupState.idle:
        return words(
          context,
          'اضغط على الخريطة لتحديد النقطة، ثم عدّل العنوان إن لزم.',
          'Tap the map to select a point, then edit the address if needed.',
        );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    unawaited(_resetTiles.close());
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final point = _selectedPoint;
    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        title: Text(words(context, 'موقع التسليم', 'Delivery location')),
        backgroundColor: AppColors.lightest,
        foregroundColor: AppColors.darkest,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: Text(
                words(
                  context,
                  'حرّك الخريطة وكبّرها، واضغط على المكان الذي تريد التسليم فيه.',
                  'Pan and zoom the map, then tap the delivery point.',
                ),
              ),
            ),
            if (_mapTileError)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        words(
                          context,
                          'تعذّر تحميل أجزاء من الخريطة. تأكد من الاتصال قبل اختيار الموقع.',
                          'Some map tiles could not load. Check your connection before selecting.',
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() => _mapTileError = false);
                        _resetTiles.add(null);
                      },
                      child: Text(words(context, 'إعادة التحميل', 'Retry map')),
                    ),
                  ],
                ),
              ),
            Expanded(
              flex: 3,
              child: FlutterMap(
                key: DeliveryLocationPicker.mapKey,
                options: MapOptions(
                  initialCenter: point ?? _damascus,
                  initialZoom: point == null ? 13 : 16,
                  minZoom: 3,
                  maxZoom: 19,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  onTap: (_, selected) => _choosePoint(selected),
                ),
                children: [
                  _mapTiles,
                  if (point != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: point,
                          width: 44,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: const Icon(
                            Icons.location_on_rounded,
                            key: DeliveryLocationPicker.markerKey,
                            color: AppColors.primary,
                            size: 44,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            // Keep the data source and licence readable and adjacent
            // to the interactive map even while zooming or editing.
            const Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Text(
                  _tileCredit,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 11, color: Colors.black87),
                ),
              ),
            ),
            Flexible(
              flex: 2,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (_lookupState == _LookupState.pending)
                            const Padding(
                              padding: EdgeInsetsDirectional.only(end: 8),
                              child: SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          Expanded(child: Text(_statusText(context))),
                          if (_lookupState == _LookupState.unavailable)
                            IconButton(
                              tooltip: words(
                                context,
                                'إعادة البحث',
                                'Retry address lookup',
                              ),
                              onPressed: () {
                                setState(
                                  () => _lookupState = _LookupState.pending,
                                );
                                _scheduleLookup();
                              },
                              icon: const Icon(Icons.refresh),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: DeliveryLocationPicker.addressKey,
                        controller: _address,
                        maxLength: 255,
                        maxLines: 2,
                        onChanged: (_) => _addressRevision++,
                        decoration: InputDecoration(
                          labelText: words(context, 'العنوان', 'Address'),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? words(
                                context,
                                'أدخل عنوان التسليم.',
                                'Enter a delivery address.',
                              )
                            : null,
                      ),
                      FilledButton.icon(
                        key: DeliveryLocationPicker.saveKey,
                        onPressed: _save,
                        icon: const Icon(Icons.check_rounded),
                        label: Text(
                          words(
                            context,
                            'حفظ موقع التسليم',
                            'Save delivery location',
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
