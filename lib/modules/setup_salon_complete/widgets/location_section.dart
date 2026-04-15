import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding_platform_interface/src/models/placemark.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/color_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/models/place_result.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';

class LocationSection extends StatelessWidget {
  const LocationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.appTheme.textTheme;
    return BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
      buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
          p.placeGeometry != c.placeGeometry || p.status != c.status,
      builder: (BuildContext context, CompleteAccountState state) =>
          GestureDetector(
            onTap: () async {
              if (state.status.isLoading) return;
              final PlaceGeometry initial =
                  state.placeGeometry ??
                  state.salon?.placeGeometry ??
                  PlaceGeometry(
                    geohash: '',
                    latitude: 24.774265,
                    longitude: 46.738586,
                  );
              final PlaceResult? result = await context.appRouter
                  .push<PlaceResult>(
                    PlacePickerRoute(initialPosition: initial.getLatLng),
                  );

              if (result == null || !context.mounted) {
                return;
              }

              final Placemark placemark = await result.resolvePlacemark();
              if (!context.mounted) {
                return;
              }

              context.read<CompleteAccountCubit>().setAddress(
                placemark: placemark,
                place: result.toPlaceGeometry(placemark: placemark),
              );
            },
            child: SizedBox(
              height: 80,
              width: double.maxFinite,
              child: ClipRRect(
                borderRadius: kDefaultRadius,
                child: Stack(
                  children: <Widget>[
                    Image.asset(
                      AppStrings.googleMapBGImage,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      height: 80,
                      decoration: BoxDecoration(
                        color: kBlackColor.withOpacity2,
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: 36,
                            maxHeight: 56,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: kWhiteColor,
                            borderRadius: BorderRadius.circular(300),
                          ),
                          child: state.placeGeometry == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.salon_location_on_map.tr(),
                                      textAlign: TextAlign.center,
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: kDarkWhiteColor500,
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 3),
                                      child: Text(
                                        state.placeGeometry?.cityCode ?? '',
                                        style: textTheme.bodyLarge,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(
                                        state.placeGeometry?.addressAr ?? '',
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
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
            ),
          ),
    );
  }
}
