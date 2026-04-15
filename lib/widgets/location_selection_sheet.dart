import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/location/salon_city.dart';
import 'package:salon_template/data/models/location/salon_neighborhood.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/feature_toggle_card.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

class LocationSelectionResult {
  const LocationSelectionResult({
    required this.city,
    required this.neighborhood,
    required this.placeGeometry,
  });

  final SalonCity city;
  final SalonNeighborhood neighborhood;
  final PlaceGeometry placeGeometry;
}

/// A bottom sheet widget that lets the user select a city and neighborhood
/// from API-driven lists, then submits the update via [SalonRepository.updateSalon].
class LocationSelectionSheet extends StatefulWidget {
  const LocationSelectionSheet({
    required this.salonRepository,
    required this.salonId,
    super.key,
    this.countryCode,
    this.existingPlaceGeometry,
    this.submitUpdateOnConfirm = true,
  });

  final SalonRepository salonRepository;
  final String salonId;
  final String? countryCode;
  final PlaceGeometry? existingPlaceGeometry;
  final bool submitUpdateOnConfirm;

  /// Shows the location selection bottom sheet and returns `true` when the
  /// user successfully updates the salon location, `false`/`null` otherwise.
  static Future<bool?> show(
    BuildContext context, {
    String? countryCode,
    PlaceGeometry? existingPlaceGeometry,
  }) {
    final AppServices appServices = GetIt.I<AppServices>();
    final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
    final String salonId = appServices.salon?.id ?? '';
    final String resolvedCountryCode =
        countryCode ??
        appServices.salon?.countryCode ??
        appServices.salon?.placeGeometry?.countryCode ??
        '';

    final SalonRepository salonRepository = SalonRepository(
      apiBaseHelper: apiBaseHelper,
      salonId: salonId,
      userId: appServices.user?.id ?? '',
    );

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (BuildContext ctx) => LocationSelectionSheet(
        salonRepository: salonRepository,
        salonId: salonId,
        countryCode: resolvedCountryCode,
        existingPlaceGeometry:
            existingPlaceGeometry ?? appServices.salon?.placeGeometry,
      ),
    );
  }

  static Future<LocationSelectionResult?> pick(
    BuildContext context, {
    String? countryCode,
    PlaceGeometry? existingPlaceGeometry,
  }) {
    final AppServices appServices = GetIt.I<AppServices>();
    final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
    final String salonId = appServices.salon?.id ?? '';
    final String resolvedCountryCode =
        countryCode ??
        appServices.salon?.countryCode ??
        appServices.salon?.placeGeometry?.countryCode ??
        '';

    final SalonRepository salonRepository = SalonRepository(
      apiBaseHelper: apiBaseHelper,
      salonId: salonId,
      userId: appServices.user?.id ?? '',
    );

    return showModalBottomSheet<LocationSelectionResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (BuildContext ctx) => LocationSelectionSheet(
        salonRepository: salonRepository,
        salonId: salonId,
        countryCode: resolvedCountryCode,
        existingPlaceGeometry:
            existingPlaceGeometry ?? appServices.salon?.placeGeometry,
        submitUpdateOnConfirm: false,
      ),
    );
  }

  @override
  State<LocationSelectionSheet> createState() => _LocationSelectionSheetState();
}

class _LocationSelectionSheetState extends State<LocationSelectionSheet> {
  QueryList<SalonCity> _cities = const QueryList<SalonCity>(
    data: <SalonCity>[],
  );
  QueryList<SalonNeighborhood> _neighborhoods =
      const QueryList<SalonNeighborhood>(data: <SalonNeighborhood>[]);

  SalonCity? _selectedCity;
  SalonNeighborhood? _selectedNeighborhood;
  final TextEditingController _searchController = TextEditingController();
  final EasyRefreshController _refreshController = EasyRefreshController();
  Timer? _searchDebounce;
  int _citiesRequestId = 0;
  int _neighborhoodsRequestId = 0;
  bool _fetchingCities = false;
  bool _fetchingNeighborhoods = false;

  bool _loadingCities = true;
  bool _loadingNeighborhoods = false;
  bool _submitting = false;
  bool _isForwardNavigation = true;
  String? _citiesError;
  String? _neighborhoodsError;

  bool get _isCurrentListLoading =>
      _selectedCity == null ? _fetchingCities : _fetchingNeighborhoods;

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  Future<bool> _loadCities({bool refresh = true}) async {
    if (_fetchingCities) return false;
    final int requestId = ++_citiesRequestId;

    logger.i('Fetching cities with query: "${_cities.currentPage}"');
    if (refresh) {
      setState(() {
        _loadingCities = true;
        _citiesError = null;
        _cities = const QueryList<SalonCity>(data: <SalonCity>[]);
      });
    }
    _fetchingCities = true;

    final Either<ApiException, QueryList<SalonCity>> result = await widget
        .salonRepository
        .getCities(
          countryCode: widget.countryCode,
          query: _searchController.text.trim(),
          oldQueryList: refresh ? null : _cities,
        );

    if (!mounted || requestId != _citiesRequestId) {
      _fetchingCities = false;
      return false;
    }
    result.fold(
      (ApiException error) => setState(() {
        _citiesError = error.message;
        _loadingCities = false;
        _fetchingCities = false;
      }),
      (QueryList<SalonCity> cities) => setState(() {
        _cities = cities;
        _citiesError = null;
        _loadingCities = false;
        _fetchingCities = false;
      }),
    );
    return result.isRight();
  }

  Future<void> _onCityTap(SalonCity city) async {
    setState(() {
      _isForwardNavigation = true;
      _selectedCity = city;
      _selectedNeighborhood = null;
      _searchController.clear();
      _neighborhoods = const QueryList<SalonNeighborhood>(
        data: <SalonNeighborhood>[],
      );
      _loadingNeighborhoods = true;
      _neighborhoodsError = null;
    });

    await _loadNeighborhoods(refresh: true);
  }

  Future<bool> _loadNeighborhoods({bool refresh = true}) async {
    if (_selectedCity == null || _fetchingNeighborhoods) return false;
    final int requestId = ++_neighborhoodsRequestId;

    if (refresh) {
      setState(() {
        _loadingNeighborhoods = true;
        _neighborhoodsError = null;
        _neighborhoods = const QueryList<SalonNeighborhood>(
          data: <SalonNeighborhood>[],
        );
      });
    }
    _fetchingNeighborhoods = true;

    final Either<ApiException, QueryList<SalonNeighborhood>> result =
        await widget.salonRepository.getNeighborhoods(
          _selectedCity!.id,
          query: _searchController.text.trim(),
          oldQueryList: refresh ? null : _neighborhoods,
        );

    if (!mounted || requestId != _neighborhoodsRequestId) {
      _fetchingNeighborhoods = false;
      return false;
    }
    result.fold(
      (ApiException error) => setState(() {
        _neighborhoodsError = error.message;
        _loadingNeighborhoods = false;
        _fetchingNeighborhoods = false;
      }),
      (QueryList<SalonNeighborhood> neighborhoods) => setState(() {
        _neighborhoods = neighborhoods;
        _neighborhoodsError = null;
        _loadingNeighborhoods = false;
        _fetchingNeighborhoods = false;
      }),
    );
    return result.isRight();
  }

  Future<IndicatorResult> _onLoad() async {
    if (_selectedCity == null) {
      if (_cities.isLastPage) {
        return IndicatorResult.noMore;
      }
      final bool success = await _loadCities(refresh: false);
      return success ? IndicatorResult.success : IndicatorResult.fail;
    }

    if (_neighborhoods.isLastPage) {
      return IndicatorResult.noMore;
    }
    final bool success = await _loadNeighborhoods(refresh: false);
    return success ? IndicatorResult.success : IndicatorResult.fail;
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      if (_selectedCity == null) {
        _citiesRequestId++;
      } else {
        _neighborhoodsRequestId++;
      }
      if (_selectedCity == null) {
        _loadCities(refresh: true);
      } else {
        _loadNeighborhoods(refresh: true);
      }
    });
  }

  Future<void> _onConfirm() async {
    if (_selectedCity == null || _selectedNeighborhood == null) return;

    final PlaceGeometry pg = PlaceGeometry(
      geohash: widget.existingPlaceGeometry?.geohash ?? '',
      latitude: widget.existingPlaceGeometry?.latitude ?? 0,
      longitude: widget.existingPlaceGeometry?.longitude ?? 0,
      countryCode:
          widget.countryCode ?? widget.existingPlaceGeometry?.countryCode ?? '',
      cityCode: _selectedCity!.id,
      address: _selectedNeighborhood!.name,
      addressAr: _selectedNeighborhood!.nameAr?.isNotEmpty == true
          ? _selectedNeighborhood!.nameAr!
          : _selectedNeighborhood!.name,
    );

    if (!widget.submitUpdateOnConfirm) {
      Navigator.of(context).pop(
        LocationSelectionResult(
          city: _selectedCity!,
          neighborhood: _selectedNeighborhood!,
          placeGeometry: pg,
        ),
      );
      return;
    }

    setState(() => _submitting = true);

    final Either<ApiException, Salon> result = await widget.salonRepository
        .updateSalon(salonId: widget.salonId, placeGeometry: pg);

    if (!mounted) return;

    result.fold(
      (ApiException error) {
        setState(() => _submitting = false);
        CustomSnackBar.error(context, message: error.message);
      },
      (Salon salon) {
        // Update local AppServices cache
        GetIt.I<AppServices>().updateSalon(salon);
        Navigator.of(context).pop(true);
      },
    );
  }

  String get _languageCode => Localizations.localeOf(context).languageCode;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;

    final bool showNeighborhoods = _selectedCity != null;

    // wrap with scroll view so the sheet can shrink when keyboard appears
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: appColors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(kRadius),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: appColors.secondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              LocaleKeys.campaign_location_required_title.tr(),
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              LocaleKeys.campaign_location_required_message.tr(),
              style: textTheme.bodyMedium?.copyWith(
                color: appColors.onSurfaceHint,
              ),
            ),
            const SizedBox(height: 16),

            // Breadcrumb: City [→ Neighborhood]
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (Widget child, Animation<double> animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: showNeighborhoods
                  ? Row(
                      key: const ValueKey<String>('breadcrumb'),
                      children: <Widget>[
                        BackButton(
                          style: ButtonStyle(
                            padding: WidgetStateProperty.all(EdgeInsets.zero),
                            minimumSize: WidgetStateProperty.all(
                              const Size(32, 32),
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => setState(() {
                            _isForwardNavigation = false;
                            _searchController.clear();
                            _selectedCity = null;
                            _selectedNeighborhood = null;
                            _neighborhoods = const QueryList<SalonNeighborhood>(
                              data: <SalonNeighborhood>[],
                            );
                          }),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _isForwardNavigation = false;
                              _searchController.clear();
                              _selectedCity = null;
                              _selectedNeighborhood = null;
                              _neighborhoods =
                                  const QueryList<SalonNeighborhood>(
                                    data: <SalonNeighborhood>[],
                                  );
                            }),
                            child: Row(
                              children: <Widget>[
                                Text(
                                  _selectedCity!.localizedName(_languageCode),
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: colorScheme.tertiary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.chevron_right, size: 18),
                                Text(
                                  LocaleKeys.campaign_select_neighborhood.tr(),
                                  style: textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Text(
                      key: const ValueKey<String>('city-header'),
                      LocaleKeys.campaign_select_city.tr(),
                      style: textTheme.titleSmall,
                    ),
            ),

            const SizedBox(height: 12),

            BorderlessTextField(
              controller: _searchController,
              hintText: LocaleKeys.search.tr(),
              prefixWidget: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.search, color: appColors.secondary),
              ),
              onChanged: _onSearchChanged,
              suffixWidget: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8.0),
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder:
                      (
                        BuildContext context,
                        TextEditingValue value,
                        Widget? child,
                      ) => SuperAnimatedListSwitcher(
                        currentIndex: _isCurrentListLoading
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
                            key: const Key('google_maps_working_hours_loading'),
                            size: 20,
                            color: appColors.primary,
                            secondRingColor: appColors.info,
                            thirdRingColor: appColors.warning,
                          ),
                          GestureDetector(
                            key: const Key('google_maps_working_hours_clear'),
                            onTap: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                            child: const ClearWidget(),
                          ),
                          kEmptyWidget,
                        ],
                      ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Content: list of cities or neighborhoods
            SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.45,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) =>
                          FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position:
                                  Tween<Offset>(
                                    begin: Offset(
                                      _isForwardNavigation ? 0.08 : -0.08,
                                      0,
                                    ),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                              child: child,
                            ),
                          ),
                  child: KeyedSubtree(
                    key: ValueKey<String>(
                      '${_selectedCity?.id ?? 'cities'}-${_searchController.text}',
                    ),
                    child: _buildScrollableList(textTheme),
                  ),
                ),
              ),
            ),

            // Confirm button — animates in when a neighbourhood is selected
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _selectedNeighborhood != null
                  ? SafeArea(
                      child: IndicatorButton(
                        text: widget.submitUpdateOnConfirm
                            ? LocaleKeys.campaign_update_location.tr()
                            : LocaleKeys.confirm.tr(),
                        onLoadingText: widget.submitUpdateOnConfirm
                            ? LocaleKeys.campaign_update_location.tr()
                            : LocaleKeys.confirm.tr(),
                        isLoading: _submitting,
                        onPressed: _onConfirm,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollableList(TextTheme textTheme) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    return EasyRefresh.builder(
      controller: _refreshController,
      resetAfterRefresh: true,
      callRefreshOverOffset: 20,
      // pull-to-refresh disabled, but infinite load remains
      onRefresh: null,
      onLoad: _onLoad,
      scrollBehaviorBuilder: (ScrollPhysics? physics) =>
          const MaterialScrollBehavior().copyWith(
            physics: const BouncingScrollPhysics(),
          ),
      header: null,
      footer: ClassicFooter(
        position: IndicatorPosition.locator,
        messageBuilder:
            (
              BuildContext context,
              IndicatorState state,
              String? text,
              DateTime? lastUpdated,
            ) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                text ?? '',
                style: textTheme.titleMedium?.copyWith(
                  color: appColors.onSurfaceHint,
                ),
              ),
            ),
        textBuilder:
            (BuildContext context, IndicatorState state, String text) =>
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    text,
                    style: textTheme.titleMedium?.copyWith(
                      color: appColors.onSurfaceHint,
                    ),
                  ),
                ),
        dragText: LocaleKeys.pull_to_refresh.tr(),
        armedText: LocaleKeys.drop_to_refresh.tr(),
        readyText: LocaleKeys.refreshing.tr(),
        processingText: LocaleKeys.refreshing.tr(),
        processedText: LocaleKeys.refreshed_successfully.tr(),
        failedText: LocaleKeys.failed_refreshed.tr(),
        noMoreText: LocaleKeys.no_more_data.tr(),
        showMessage: false,
      ),

      childBuilder: (BuildContext context, ScrollPhysics physics) =>
          _buildList(textTheme, physics),
    );
  }

  Widget _buildList(TextTheme textTheme, ScrollPhysics physics) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    final AppTextStyles appTextStyles = Theme.of(
      context,
    ).extension<AppTextStyles>()!;
    final bool isNeighborhoodStep = _selectedCity != null;

    // helper to turn a list of cards into sliver children with separators
    SliverList sliverFromItems(List<Widget> items) => SliverList(
      delegate: SliverChildBuilderDelegate((BuildContext context, int i) {
        if (i.isEven) {
          return items[i ~/ 2];
        }
        return kGap15;
      }, childCount: items.isEmpty ? 0 : items.length * 2 - 1),
    );

    List<Widget> buildCityWidgets() => _cities.data.map((SalonCity city) {
      final bool isSelected = _selectedCity?.id == city.id;
      return FeatureToggleCard(
        availabilityNotifier: ValueNotifier<bool?>(true),
        isContextEnabled: true,
        value: isSelected,
        isLoading: false,
        onTap: () => _onCityTap(city),
        onChanged: (bool _) {},
        titleWidget: Text(
          city.localizedName(_languageCode),
          style: appTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.normal,
          ),
        ),
        toggleWidget: isSelected
            ? Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
              )
            : Icon(Icons.location_on_outlined, color: appColors.secondary),
        icon: null,
      );
    }).toList();

    List<Widget> buildNeighborhoodWidgets() =>
        _neighborhoods.data.map((SalonNeighborhood neighborhood) {
          final bool isSelected = _selectedNeighborhood?.id == neighborhood.id;
          return FeatureToggleCard(
            availabilityNotifier: ValueNotifier<bool?>(true),
            isContextEnabled: true,
            value: isSelected,
            isLoading: false,
            onChanged: (bool _) {},
            onTap: () => setState(() {
              _selectedNeighborhood = neighborhood;
            }),
            toggleWidget: isSelected
                ? Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : Icon(Icons.location_on_outlined, color: appColors.secondary),
            titleWidget: Text(
              neighborhood.localizedName(_languageCode),
              style: appTextStyles.labelLarge.copyWith(
                fontWeight: FontWeight.normal,
              ),
            ),
            icon: null,
          );
        }).toList();

    // build sliver structure based on current step
    List<Widget> slivers = <Widget>[];
    if (!isNeighborhoodStep) {
      if (_loadingCities && _cities.data.isEmpty) {
        slivers.add(
          sliverFromItems(
            List<Widget>.generate(
              3,
              (_) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: FeatureToggleCard(
                  isShimmering: true,
                  availabilityNotifier: ValueNotifier<bool?>(null),
                  isContextEnabled: false,
                  value: false,
                  isLoading: false,
                  onChanged: (_) {},
                  title: 'City',
                  icon: null,
                ),
              ),
            ),
          ),
        );
      } else if (_citiesError != null) {
        slivers.add(
          SliverToBoxAdapter(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _citiesError!,
                  style: textTheme.bodyMedium?.copyWith(color: appColors.error),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _loadCities(refresh: true),
                  child: Text(LocaleKeys.retry.tr()),
                ),
              ],
            ),
          ),
        );
      } else if (_cities.data.isEmpty) {
        slivers.add(
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(LocaleKeys.no_results_found.tr())),
          ),
        );
      } else {
        slivers.add(sliverFromItems(buildCityWidgets()));
      }
    } else {
      if (_loadingNeighborhoods && _neighborhoods.data.isEmpty) {
        slivers.add(
          sliverFromItems(
            List<Widget>.generate(
              3,
              (_) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: FeatureToggleCard(
                  isShimmering: true,
                  availabilityNotifier: ValueNotifier<bool?>(null),
                  isContextEnabled: false,
                  value: false,
                  isLoading: false,
                  onChanged: (_) {},
                  title: 'Neighborhood',
                  icon: null,
                ),
              ),
            ),
          ),
        );
      } else if (_neighborhoodsError != null) {
        slivers.add(
          SliverToBoxAdapter(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _neighborhoodsError!,
                  style: textTheme.bodyMedium?.copyWith(color: appColors.error),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _loadNeighborhoods(refresh: true),
                  child: Text(LocaleKeys.retry.tr()),
                ),
              ],
            ),
          ),
        );
      } else if (_neighborhoods.data.isEmpty) {
        slivers.add(
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(LocaleKeys.no_results_found.tr())),
          ),
        );
      } else {
        slivers.add(sliverFromItems(buildNeighborhoodWidgets()));
      }
    }

    // footer locator for EasyRefresh
    slivers.add(const FooterLocator.sliver());

    return CustomScrollView(physics: physics, slivers: slivers);
  }
}
