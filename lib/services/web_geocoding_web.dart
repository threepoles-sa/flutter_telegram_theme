import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';

class WebGeocodingResult {
  const WebGeocodingResult({
    required this.name,
    required this.address,
    this.placeId,
  });

  final String name;
  final String address;
  final String? placeId;
}

Future<WebGeocodingResult?> reverseGeocodeWeb(double lat, double lng) async {
  try {
    final Completer<WebGeocodingResult?> completer =
        Completer<WebGeocodingResult?>();

    final JSAny? googleAny = globalContext['google'];
    if (googleAny == null) {
      return null;
    }
    final JSObject google = googleAny as JSObject;

    final JSAny? mapsAny = google['maps'];
    if (mapsAny == null) {
      return null;
    }
    final JSObject maps = mapsAny as JSObject;

    final JSAny? geocoderClassAny = maps['Geocoder'];
    if (geocoderClassAny == null) {
      return null;
    }
    final JSFunction geocoderClass = geocoderClassAny as JSFunction;

    final JSObject geocoder = geocoderClass.callAsConstructor<JSObject>();
    final JSFunction objectConstructor = globalContext['Object'] as JSFunction;

    final JSObject location = objectConstructor.callAsConstructor<JSObject>();
    location['lat'] = lat.toJS;
    location['lng'] = lng.toJS;

    final JSObject request = objectConstructor.callAsConstructor<JSObject>();
    request['location'] = location;

    final JSFunction callback = ((JSAny? resultsAny, JSAny? statusAny) {
      if (completer.isCompleted) {
        return;
      }

      try {
        final String statusValue = (statusAny as JSString?)?.toDart ?? '';
        if (statusValue != 'OK') {
          completer.complete(null);
          return;
        }

        final List<JSAny?> resultList =
            (resultsAny as JSArray<JSAny?>?)?.toDart ?? <JSAny?>[];
        if (resultList.isEmpty) {
          completer.complete(null);
          return;
        }

        final JSObject first = resultList.first! as JSObject;
        final String formattedAddress =
            (first['formatted_address'] as JSString?)?.toDart.trim() ?? '';
        final String? placeId = (first['place_id'] as JSString?)?.toDart;

        String name = formattedAddress;
        final List<JSAny?> components =
            (first['address_components'] as JSArray<JSAny?>?)?.toDart ??
            <JSAny?>[];

        for (final JSAny? componentAny in components) {
          if (componentAny == null) {
            continue;
          }

          final JSObject component = componentAny as JSObject;
          final List<JSAny?> types =
              (component['types'] as JSArray<JSAny?>?)?.toDart ?? <JSAny?>[];

          final List<String> typeValues = types
              .whereType<JSString>()
              .map((JSString value) => value.toDart)
              .toList(growable: false);

          final bool isPoi =
              typeValues.contains('point_of_interest') ||
              typeValues.contains('establishment') ||
              typeValues.contains('premise');

          if (isPoi) {
            final String? longName =
                (component['long_name'] as JSString?)?.toDart;
            if (longName != null && longName.trim().isNotEmpty) {
              name = longName.trim();
              break;
            }
          }
        }

        completer.complete(
          WebGeocodingResult(
            name: name,
            address: formattedAddress.isNotEmpty ? formattedAddress : name,
            placeId: placeId,
          ),
        );
      } catch (_) {
        completer.complete(null);
      }
    }).toJS;

    geocoder.callMethodVarArgs<JSAny?>('geocode'.toJS, <JSAny?>[
      request,
      callback,
    ]);

    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => null,
    );
  } catch (e) {
    return null;
  }
}
