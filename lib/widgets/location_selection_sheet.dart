import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/location/salon_city.dart';
import 'package:salon_template/data/models/location/salon_neighborhood.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/feature_toggle_card.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

/// A bottom sheet widget that lets the user select a city and neighborhood
/// from API-driven lists, then submits the update via [SalonRepository.updateSalon].
class LocationSelectionSheet extends StatefulWidget {
  const LocationSelectionSheet({
    super.key,
    required this.salonRepository,
    required this.salonId,
    this.countryCode,
    this.existingPlaceGeometry,
  });

  final SalonRepository salonRepository;
  final String salonId;
  final String? countryCode;
  final PlaceGeometry? existingPlaceGeometry;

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
  final EasyRefreshController _refreshController = EasyRefreshController(
    controlFinishRefresh: true,
    controlFinishLoad: true,
  );
  Timer? _searchDebounce;

  bool _loadingCities = true;
  bool _loadingNeighborhoods = false;
  bool _submitting = false;
  bool _isForwardNavigation = true;
  String? _citiesError;
  String? _neighborhoodsError;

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
    if (refresh) {
      setState(() {
        _loadingCities = true;
        _citiesError = null;
        _cities = const QueryList<SalonCity>(data: <SalonCity>[]);
      });
    }

    final result = await widget.salonRepository.getCities(
      countryCode: widget.countryCode,
      query: _searchController.text.trim(),
      oldQueryList: refresh ? null : _cities,
    );

    if (!mounted) return false;
    result.fold(
      (error) => setState(() {
        _citiesError = error.message;
        _loadingCities = false;
      }),
      (cities) => setState(() {
        _cities = cities;
        _loadingCities = false;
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
    if (_selectedCity == null) return false;

    if (refresh) {
      setState(() {
        _loadingNeighborhoods = true;
        _neighborhoodsError = null;
        _neighborhoods = const QueryList<SalonNeighborhood>(
          data: <SalonNeighborhood>[],
        );
      });
    }

    final result = await widget.salonRepository.getNeighborhoods(
      _selectedCity!.id,
      query: _searchController.text.trim(),
      oldQueryList: refresh ? null : _neighborhoods,
    );

    if (!mounted) return false;
    result.fold(
      (error) => setState(() {
        _neighborhoodsError = error.message;
        _loadingNeighborhoods = false;
      }),
      (neighborhoods) => setState(() {
        _neighborhoods = neighborhoods;
        _loadingNeighborhoods = false;
      }),
    );
    return result.isRight();
  }

  Future<IndicatorResult> _onRefresh() async {
    final bool success = _selectedCity == null
        ? await _loadCities(refresh: true)
        : await _loadNeighborhoods(refresh: true);
    return success ? IndicatorResult.success : IndicatorResult.fail;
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
        _loadCities(refresh: true);
      } else {
        _loadNeighborhoods(refresh: true);
      }
    });
  }

  Future<void> _onConfirm() async {
    if (_selectedCity == null || _selectedNeighborhood == null) return;

    setState(() => _submitting = true);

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

    final result = await widget.salonRepository.updateSalon(
      salonId: widget.salonId,
      placeGeometry: pg,
    );

    if (!mounted) return;

    result.fold(
      (error) {
        setState(() => _submitting = false);
        CustomSnackBar.error(context, message: error.message);
      },
      (salon) {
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

    final bool showNeighborhoods = _selectedCity != null;

    return Container(
      decoration: const BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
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
                color: kDarkWhiteColor400,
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
            style: textTheme.bodyMedium?.copyWith(color: kDarkWhiteColor500),
          ),
          const SizedBox(height: 16),

          // Breadcrumb: City [→ Neighborhood]
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (Widget child, Animation<double> animation) =>
                FadeTransition(opacity: animation, child: child),
            child: showNeighborhoods
                ? GestureDetector(
                    key: const ValueKey<String>('breadcrumb'),
                    onTap: () => setState(() {
                      _isForwardNavigation = false;
                      _searchController.clear();
                      _selectedCity = null;
                      _selectedNeighborhood = null;
                      _neighborhoods = const QueryList<SalonNeighborhood>(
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
            prefixWidget: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.search, color: kDarkWhiteColor400),
            ),
            onChanged: _onSearchChanged,
          ),

          const SizedBox(height: 12),

          // Content: list of cities or neighborhoods
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.45,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (Widget child, Animation<double> animation) =>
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

          // Confirm button — animates in when a neighbourhood is selected
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _selectedNeighborhood != null
                ? SafeArea(
                    child: IndicatorButton(
                      text: LocaleKeys.campaign_update_location.tr(),
                      onLoadingText: LocaleKeys.campaign_update_location.tr(),
                      isLoading: _submitting,
                      onPressed: _onConfirm,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollableList(TextTheme textTheme) {
    return EasyRefresh.builder(
      controller: _refreshController,
      resetAfterRefresh: true,
      callRefreshOverOffset: 60,
      onRefresh: _onRefresh,
      onLoad: _onLoad,
      scrollBehaviorBuilder: (ScrollPhysics? physics) =>
          const MaterialScrollBehavior().copyWith(
            physics: const BouncingScrollPhysics(),
          ),
      header: ClassicHeader(
        position: IndicatorPosition.locator,
        showMessage: false,
        safeArea: true,
        clamping: false,
        spacing: 0,
        triggerOffset: 24,
        dragText: LocaleKeys.pull_to_refresh.tr(),
        armedText: LocaleKeys.drop_to_refresh.tr(),
        readyText: LocaleKeys.refreshing.tr(),
        processingText: LocaleKeys.refreshing.tr(),
        processedText: LocaleKeys.refreshed_successfully.tr(),
        failedText: LocaleKeys.failed_refreshed.tr(),
      ),
      footer: ClassicFooter(
        showMessage: false,
        noMoreText: LocaleKeys.no_more_data.tr(),
        readyText: LocaleKeys.refreshing.tr(),
        processingText: LocaleKeys.refreshing.tr(),
        processedText: LocaleKeys.refreshed_successfully.tr(),
        failedText: LocaleKeys.failed_refreshed.tr(),
      ),
      childBuilder: (BuildContext context, ScrollPhysics physics) =>
          _buildList(textTheme, physics),
    );
  }

  Widget _buildList(TextTheme textTheme, ScrollPhysics physics) {
    final bool isNeighborhoodStep = _selectedCity != null;

    if (!isNeighborhoodStep) {
      // City selection step
      if (_loadingCities) {
        // show three shimmering cards while cities load
        return ListView(
          physics: physics,
          children: List<Widget>.generate(
            3,
            (_) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: FeatureToggleCard(
                compact: true,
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
        );
      }
      if (_citiesError != null) {
        return ListView(
          physics: physics,
          children: <Widget>[
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(_citiesError!, style: const TextStyle(color: kRedColor)),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _loadCities(refresh: true),
                  child: Text(LocaleKeys.retry.tr()),
                ),
              ],
            ),
          ],
        );
      }
      if (_cities.data.isEmpty) {
        return ListView(
          physics: physics,
          children: <Widget>[
            Center(child: Text(LocaleKeys.no_results_found.tr())),
          ],
        );
      }
      return ListView.separated(
        physics: physics,
        shrinkWrap: true,
        itemCount: _cities.data.length,
        separatorBuilder: (_, __) => kGap10,
        itemBuilder: (BuildContext context, int index) {
          final SalonCity city = _cities.data[index];
          final bool isSelected = _selectedCity?.id == city.id;
          return FeatureToggleCard(
            // compact, icon-less radio item
            compact: true,
            availabilityNotifier: ValueNotifier<bool?>(true),
            isContextEnabled: true,
            value: isSelected,
            isLoading: false,
            onTap: () => _onCityTap(city),
            onChanged: (bool _) {},
            titleWidget: Text(
              city.localizedName(_languageCode),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),

            toggleWidget: isSelected
                ? Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : const Icon(
                    Icons.location_on_outlined,
                    color: kDarkWhiteColor400,
                  ),
            icon: null,
          );
        },
      );
    } else {
      // Neighborhood selection step
      if (_loadingNeighborhoods) {
        return ListView(
          physics: physics,
          children: List<Widget>.generate(
            3,
            (_) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: FeatureToggleCard(
                compact: true,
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
        );
      }
      if (_neighborhoodsError != null) {
        return ListView(
          physics: physics,
          children: <Widget>[
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _neighborhoodsError!,
                  style: const TextStyle(color: kRedColor),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _loadNeighborhoods(refresh: true),
                  child: Text(LocaleKeys.retry.tr()),
                ),
              ],
            ),
          ],
        );
      }
      if (_neighborhoods.data.isEmpty) {
        return ListView(
          physics: physics,
          children: <Widget>[
            Center(child: Text(LocaleKeys.no_results_found.tr())),
          ],
        );
      }
      return ListView.separated(
        physics: physics,
        shrinkWrap: true,
        itemCount: _neighborhoods.data.length,
        separatorBuilder: (_, __) => kGap10,
        itemBuilder: (BuildContext context, int index) {
          final SalonNeighborhood neighborhood = _neighborhoods.data[index];
          final bool isSelected = _selectedNeighborhood?.id == neighborhood.id;
          return FeatureToggleCard(
            compact: true,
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
                : const Icon(
                    Icons.location_on_outlined,
                    color: kDarkWhiteColor400,
                  ),
            titleWidget: Text(
              neighborhood.localizedName(_languageCode),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
            icon: null,
          );
        },
      );
    }
  }
}
