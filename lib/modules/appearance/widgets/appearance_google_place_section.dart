import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/core/utils/google_place_url_utils.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';

class AppearanceGooglePlaceSection extends StatefulWidget {
  const AppearanceGooglePlaceSection({required this.settings, super.key});

  final AppearanceSettings settings;

  @override
  State<AppearanceGooglePlaceSection> createState() =>
      _AppearanceGooglePlaceSectionState();
}

class _AppearanceGooglePlaceSectionState
    extends State<AppearanceGooglePlaceSection> {
  late TextEditingController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized && widget.settings.googlePlaceId != null) {
      _controller.text = widget.settings.googlePlaceId!;
      _initialized = true;
    }
  }

  @override
  void didUpdateWidget(covariant AppearanceGooglePlaceSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_initialized &&
        widget.settings.googlePlaceId != null &&
        widget.settings.googlePlaceId != _controller.text) {
      _controller.text = widget.settings.googlePlaceId!;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validatePlace() {
    final String url = _controller.text.trim();
    context.read<AppearanceCubit>().validateGooglePlaceUrl(url);
  }

  void _clearPlace() {
    _controller.clear();
    context.read<AppearanceCubit>().updateGooglePlaceUrl(null);
    context.read<AppearanceCubit>().clearPlaceValidation();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;

    return BlocBuilder<AppearanceCubit, AppearanceState>(
      buildWhen: (AppearanceState previous, AppearanceState current) =>
          previous.placeValidationStatus != current.placeValidationStatus ||
          previous.placeError != current.placeError ||
          previous.validatedPlaceName != current.validatedPlaceName ||
          previous.settings.googlePlaceId != current.settings.googlePlaceId,
      builder: (BuildContext context, AppearanceState state) {
        final bool isLoading =
            state.placeValidationStatus == PlaceValidationStatus.loading;
        final bool isValid =
            state.placeValidationStatus == PlaceValidationStatus.valid;
        final bool isError =
            state.placeValidationStatus == PlaceValidationStatus.error ||
            state.placeValidationStatus == PlaceValidationStatus.invalid;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Input Section
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  // BorderlessTextField
                  Expanded(
                    child: BorderlessTextField(
                      controller: _controller,
                      enabled: !isLoading,
                      hintText: LocaleKeys.google_maps_link.tr(),
                      maxLines: 1,
                      minLines: 1,
                      onChanged: (String value) {
                        setState(() {});
                        if (state.placeValidationStatus !=
                            PlaceValidationStatus.initial) {
                          context
                              .read<AppearanceCubit>()
                              .clearPlaceValidation();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Validate Button
                  SizedBox(
                    width: 90,
                    child: IndicatorButton(
                      onPressed: _validatePlace,
                      isLoading: isLoading,
                      isEnabled:
                          !isLoading && _controller.text.trim().isNotEmpty,
                      text: LocaleKeys.validate.tr(),
                      height: 40,
                      bgColor: appColors.primaryVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Status Message
              if (isValid)
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.check_circle,
                      color: appColors.statusSuccess,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        LocaleKeys.place_valid.tr(
                          namedArgs: <String, String>{
                            'placeName': state.validatedPlaceName ?? '',
                            'placeId': state.settings.googlePlaceId != null
                                ? GooglePlaceUrlUtils.urlToPlaceId(
                                    state.settings.googlePlaceId!,
                                  )
                                : '',
                          },
                        ),
                        style: textTheme.bodySmall?.copyWith(
                          color: appColors.statusSuccess,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_controller.text.isNotEmpty)
                      GestureDetector(
                        onTap: _clearPlace,
                        child: Text(
                          LocaleKeys.clear.tr(),
                          style: textTheme.labelSmall?.copyWith(
                            color: appColors.error,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                  ],
                )
              else if (isError && state.placeError != null)
                Row(
                  children: <Widget>[
                    Icon(Icons.error, color: appColors.error, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.placeError!,
                        style: textTheme.bodySmall?.copyWith(
                          color: appColors.error,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
