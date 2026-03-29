import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/models/place_result.dart';
import 'package:salon_template/widgets/place_picker_body.dart';

@RoutePage()
class PlacePickerView extends StatelessWidget {
  final LatLng? initialPosition;
  final bool isPickOpeningHours;
  final void Function(Map<String, dynamic> result)? onPlacePicked;

  const PlacePickerView({
    super.key,
    this.initialPosition,
    this.isPickOpeningHours = false,
    this.onPlacePicked,
  });

  @override
  Widget build(BuildContext context) {
    final void Function(Map<String, dynamic> result)? onPlacePickedCallback =
        onPlacePicked;

    return PlacePickerBody(
      initialPosition: initialPosition,
      includeOpeningHours: isPickOpeningHours,
      onConfirmed: onPlacePickedCallback == null
          ? null
          : (PlaceResult result) async {
              final Map<String, dynamic> legacyResult = await result
                  .toLegacyMap();
              if (!isPickOpeningHours) {
                legacyResult['opening_hours'] = <dynamic>[];
              }
              onPlacePickedCallback(legacyResult);

              if (context.mounted) {
                await context.appRouter.maybePop();
              }
            },
    );
  }
}
