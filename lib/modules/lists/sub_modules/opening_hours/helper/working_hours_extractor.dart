import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:external_app_launcher/external_app_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:nested/nested.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/color_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/repositories/google_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/cubit/opening_hours_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:url_launcher/url_launcher.dart';

final class WorkingHoursExtractor {
  WorkingHoursExtractor._();

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(minutes: 2), // Connection timeout
      receiveTimeout: const Duration(minutes: 2), // Receiving timeout
      sendTimeout: const Duration(minutes: 2), // Sending timeout
    ),
  );

  static Future<void> showGoogleTimePicker({
    required BuildContext context,
    required OpeningHoursCubit cubit,
  }) async {
    final TextEditingController urlController = TextEditingController();
    RequestStatus requestStatus = RequestStatus.initial;
    List<WeekDay>? fetchedWeekDays;

    // debounce timer used when url changes
    Timer? _debounce;

    Future<void> _tryFetch(
      String url,
      BuildContext ctx,
      void Function(void Function()) setState,
    ) async {
      try {
        // ignore empty urls
        if (!url.isURL) {
          return;
        }
        if (!ctx.mounted) return;
        setState(() {
          requestStatus = RequestStatus.loading;
        });
        final Either<ApiException, List<WeekDay>> result =
            await fetchPlaceDetails(url);
        if (!ctx.mounted) return;
        result.fold(
          (ApiException error) {
            if (ctx.mounted) {
              setState(() {
                requestStatus = RequestStatus.failure;
              });
            }
          },
          (List<WeekDay> days) {
            if (ctx.mounted) {
              setState(() {
                requestStatus = RequestStatus.success;
                fetchedWeekDays = days;
              });
            }
          },
        );
      } catch (e, s) {
        logger.e('Error in _tryFetch', error: e, stackTrace: s);
      } finally {
        if (ctx.mounted) {
          setState(() {
            requestStatus = RequestStatus.initial;
          });
        }
        // Cancel debounce timer if still active
        if (_debounce?.isActive ?? false) {
          _debounce!.cancel();
        }
      }
    }

    await CustomBottomSheet.show(
      context,
      height: 800,
      title: LocaleKeys.google_maps_working_hours.tr(),
      widget: (BuildContext context) {
        final TextTheme textTheme = context.textTheme;
        return MultiBlocProvider(
          providers: <SingleChildWidget>[
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: GetIt.I<UserSettingsCubit>()),
          ],
          child: StatefulBuilder(
            builder: (BuildContext context, setState) => Column(
              children: <Widget>[
                Expanded(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(top: 20),
                    children: <Widget>[
                      // Extract from google maps
                      GestureDetector(
                        onTap: () async {
                          await context.appRouter.push(
                            PlacePickerRoute(
                              // initialPosition: placeGeometry.getLatLng,
                              isPickOpeningHours: true,
                              onPlacePicked: (Map<String, dynamic> result) =>
                                  setState(() {
                                    fetchedWeekDays = result['opening_hours'];
                                  }),
                            ),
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
                                  width: double.maxFinite,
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
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 0,
                                        horizontal: 16,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: kWhiteColor,
                                        borderRadius: BorderRadius.circular(
                                          300,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Text(
                                            LocaleKeys.google_maps_extraction
                                                .tr(),
                                            textAlign: TextAlign.center,
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: kDarkWhiteColor500,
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
                      kGap10,

                      // Or filling it manually
                      Row(
                        spacing: 8,
                        children: <Widget>[
                          // Line
                          const Expanded(
                            child: Divider(
                              height: 1,
                              color: kDarkWhiteColor500,
                            ),
                          ),

                          // OR
                          Text(
                            LocaleKeys.or.tr(),
                            style: textTheme.bodyLarge?.copyWith(
                              color: kDarkWhiteColor500,
                            ),
                          ),

                          // Line
                          const Expanded(
                            child: Divider(
                              height: 1,
                              color: kDarkWhiteColor500,
                            ),
                          ),
                        ],
                      ),
                      kGap10,

                      // Url field
                      BorderlessTextField(
                        controller: urlController,
                        labelWidget: Text(
                          LocaleKeys.google_maps_site_link.tr(),
                        ),
                        enabled: !requestStatus.isLoading,
                        // autoHideSuffix: ,
                        onChanged: (String value) {
                          // start/restart debounce
                          if (_debounce?.isActive ?? false) {
                            _debounce!.cancel();
                          }
                          _debounce = Timer(
                            const Duration(milliseconds: 500),
                            () {
                              _tryFetch(value, context, setState);
                            },
                          );
                        },
                        suffixWidget: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 8.0),
                          child: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: urlController,
                            builder:
                                (
                                  BuildContext context,
                                  TextEditingValue value,
                                  Widget? child,
                                ) => SuperAnimatedListSwitcher(
                                  currentIndex: requestStatus.isLoading
                                      ? 0
                                      : value.text.isNotEmpty
                                      ? 1
                                      : 2,
                                  animations: <SuperAnimationStep>[
                                    const SuperAnimationStep.slide(
                                      begin: Offset(-0.2, 0),
                                      end: Offset(0, 0),
                                      curve: Curves.easeOut,
                                    ),
                                    const SuperAnimationStep.fade(
                                      begin: 0,
                                      end: 1,
                                      curve: Curves.easeOut,
                                    ),
                                  ],
                                  items: <Widget>[
                                    LoadingAnimationWidget.discreteCircle(
                                      key: const Key(
                                        'google_maps_working_hours_loading',
                                      ),
                                      size: 20,
                                      color: kPrimaryColor,
                                      secondRingColor: kBlueColor,
                                      thirdRingColor: kOrangeColor,
                                    ),
                                    GestureDetector(
                                      key: const Key(
                                        'google_maps_working_hours_clear',
                                      ),
                                      onTap: () => urlController.clear(),
                                      child: const ClearWidget(),
                                    ),
                                    GestureDetector(
                                      onTap: () => unawaited(_launchMaps()),
                                      child: const Icon(
                                        key: Key('google_maps_icon'),
                                        IconsaxPlusBold.map,
                                        color: kBlackColor750,
                                        size: 30,
                                      ),
                                    ),
                                  ],
                                ),
                          ),
                        ),
                      ),
                      kGap30,

                      // Fetched working hours
                      BlocSelector<
                        UserSettingsCubit,
                        UserSettingsState,
                        String
                      >(
                        selector: (UserSettingsState state) =>
                            state.userPreferences.timeFormat,
                        builder: (BuildContext context, String timeFormat) =>
                            SuperAnimatedVisibility(
                              visible: fetchedWeekDays?.isNotEmpty ?? false,
                              key: const Key('working_hours_preview'),
                              animations: <SuperAnimationStep>[
                                const SuperAnimationStep.scale(
                                  begin: 0.80,
                                  end: 1.0,
                                  curve: Curves.easeOut,
                                ),
                                const SuperAnimationStep.size(
                                  begin: 0.0,
                                  end: 1.0,
                                  axisAlignment: 0,
                                  axis: Axis.horizontal,
                                  curve: Curves.easeOut,
                                ),
                                const SuperAnimationStep.fade(
                                  begin: 0,
                                  end: 1,
                                  curve: Curves.easeOut,
                                ),
                              ],
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  kGap15,
                                  // Card container
                                  Container(
                                    decoration: BoxDecoration(
                                      color: kWhiteColor100,
                                      borderRadius: kDefaultRadius,
                                      border: Border.all(color: kWhiteColor200),
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        // Section header
                                        Row(
                                          spacing: 6,
                                          children: <Widget>[
                                            const Icon(
                                              IconsaxPlusBold.clock,
                                              size: 16,
                                              color: kDarkGreenColor,
                                            ),
                                            Text(
                                              LocaleKeys.opening_hours.tr(),
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        kGap8,
                                        const Divider(
                                          height: 1,
                                          color: kWhiteColor300,
                                        ),
                                        kGap8,
                                        // Day rows
                                        ...?fetchedWeekDays?.map(
                                          (WeekDay day) => _buildDayRow(
                                            day,
                                            textTheme,
                                            timeFormat,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  kGap10,
                                ],
                              ),
                            ),
                      ),
                    ],
                  ),
                ),

                // Apply button
                Row(
                  spacing: 14,
                  children: <Widget>[
                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(LocaleKeys.cancel.tr()),
                      ),
                    ),

                    // Apply button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (fetchedWeekDays != null) {
                            context.read<OpeningHoursCubit>().updateWorkHors(
                              weekDays: fetchedWeekDays!,
                            );
                            Navigator.of(context).maybePop();
                          } else {
                            context.showWarningSnackBar(
                              message: LocaleKeys.no_working_hours_to_use.tr(),
                            );
                          }
                        },
                        child: Text(LocaleKeys.use.tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      if (_debounce?.isActive ?? false) {
        _debounce!.cancel();
      }
    });
  }

  static Future<void> _launchMaps() async {
    const String androidPackageName = 'com.google.android.apps.maps';
    const String iosUrlScheme = 'comgooglemaps://';

    // 1. Check if the app is actually installed
    final bool isInstalled = await LaunchApp.isAppInstalled(
      androidPackageName: androidPackageName,
      iosUrlScheme: iosUrlScheme,
    );

    if (isInstalled) {
      // 2. Open the app directly (disable store redirect)
      await LaunchApp.openApp(
        androidPackageName: androidPackageName,
        iosUrlScheme: iosUrlScheme,
        openStore: false,
      );
    } else {
      // 3. Fallback to browser using url_launcher
      final Uri webUri = Uri.parse('https://maps.google.com/');
      if (await canLaunchUrl(webUri)) {
        await launchUrl(
          webUri,
          mode:
              LaunchMode.externalApplication, // Opens in default system browser
        );
      } else {
        throw Exception('Could not launch the browser fallback.');
      }
    }
  }

  static Future<String> _resolveShortenedUrl(String url) async {
    try {
      final Response response = await _dio.head(
        url,
        options: Options(
          followRedirects: false, // Don't follow redirects
          receiveTimeout: const Duration(minutes: 2), // Receiving timeout
          sendTimeout: const Duration(minutes: 2), // Sending timeout
          validateStatus: (int? status) =>
              status! < 400, // Allow redirect responses
        ),
      );

      if (response.statusCode == 301 || response.statusCode == 302) {
        logger.i('Redirected URL:  [32m${response.headers} [0m');
        final String resolvedUrl = response.headers['location']?.first ?? url;

        return resolvedUrl;
      }

      return url; // If no redirection, return original URL
    } catch (e, s) {
      logger.e('Error resolving URL', error: e, stackTrace: s);
      throw Exception('Failed to resolve shortened URL.');
    }
  }

  /// Builds a single day row in the working hours preview.
  static Widget _buildDayRow(
    WeekDay day,
    TextTheme textTheme,
    String timeFormat,
  ) {
    final bool isOpen = day.isOpen && day.periods.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Indicator dot
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOpen ? kGreenColor : kDarkWhiteColor,
              ),
            ),
          ),
          kGap8,
          // Day name
          SizedBox(
            width: 72,
            child: Text(
              day.name.tr(),
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isOpen ? kBlackColor : kDarkWhiteColor500,
              ),
            ),
          ),
          kGap8,
          // Periods or Closed label
          Expanded(
            child: isOpen
                ? Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: day.periods
                        .map(
                          (Period period) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: kGreenColor100,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              '${period.from.formatDateToTime(timeFormat: timeFormat)} – ${period.to.formatDateToTime(timeFormat: timeFormat)}',
                              style: textTheme.bodySmall?.copyWith(
                                color: kDarkGreenColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      LocaleKeys.closed.tr(),
                      style: textTheme.bodySmall?.copyWith(color: kRedColor),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  static Future<Either<ApiException, List<WeekDay>>> fetchPlaceDetails(
    String url,
  ) async {
    final GoogleRepository _googleRepository = GoogleRepository(
      GetIt.I<ApiBaseHelper>(),
    );
    final String resolvedUrl = await _resolveShortenedUrl(url);
    final Uri uri = Uri.parse(resolvedUrl);

    // Only log path segment if enough segments exist
    if (uri.pathSegments.length >= 3) {
      logger.i(
        'Resolved URL: $resolvedUrl\n\n${uri.pathSegments[uri.pathSegments.length - 3]}',
      );
    } else {
      logger.i('Resolved URL: $resolvedUrl (not enough path segments for -3)');
    }

    // Try fetch working hours
    final RegExp regExp = RegExp(r'/data=!4m2!3m1!1s[^/]+');
    final String searchQuery =
        uri.pathSegments.lastOrNull?.replaceAll(regExp, '') ??
        uri.path.replaceAll(regExp, '');
    final String fullAddress = uri.path.replaceAll(regExp, '');

    return _googleRepository
        .getWorkingHours(
          Env.googleMapsApiKey,
          searchQuery,
          fullAddress.replaceFirst('/maps/place/', ''),
        )
        .then(
          (Either<ApiException, List<WeekDay>> value) => value.fold(
            (ApiException error) {
              logger.e('Error: $error');
              final Hub hub = Sentry.clone();
              hub.captureException(<String, dynamic>{
                'function': 'fetchPlaceDetails',
                'message': error.message,
              });
              return Left<ApiException, List<WeekDay>>(error);
            },
            (List<WeekDay> workingDays) =>
                Right<ApiException, List<WeekDay>>(workingDays),
          ),
        );
  }
}
