import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart'
    as places_sdk;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/models/place_result.dart';
import 'package:salon_template/services/places_service.dart';
import 'package:salon_template/services/web_geocoding.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';

class PlacePickerBody extends StatefulWidget {
  const PlacePickerBody({
    super.key,
    this.initialPosition,
    this.onConfirmed,
    this.includeOpeningHours = false,
  });

  final LatLng? initialPosition;
  final FutureOr<void> Function(PlaceResult result)? onConfirmed;
  final bool includeOpeningHours;

  @override
  State<PlacePickerBody> createState() => _PlacePickerBodyState();
}

class _PlacePickerBodyState extends State<PlacePickerBody> {
  static const Duration _debounceDuration = Duration(milliseconds: 400);
  static const double _mapZoom = 17;
  static const double _minZoom = 2;
  static const double _maxZoom = 21;
  static const double _pinIconSize = 48;
  static const double _pinTipOffset = _pinIconSize / 2;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final PlacesService _placesService = PlacesService.instance;

  GoogleMapController? _mapController;
  Completer<void> _mapCreatedCompleter = Completer<void>();
  Future<void> _cameraCommandQueue = Future<void>.value();
  Timer? _debounce;

  List<places_sdk.AutocompletePrediction> _predictions =
      <places_sdk.AutocompletePrediction>[];
  PlaceResult? _selectedPlace;

  bool _isSearching = false;
  bool _isLoadingDetails = false;
  bool _isReverseGeocoding = false;
  bool _skipNextIdleGeocode = false;
  bool _isAnimatingToSearchResult = false;
  int _reverseGeocodeRequestId = 0;
  bool _hasMapInteraction = false;
  DateTime? _ignoreMapTapUntil;
  DateTime? _mapCreatedAt;
  int _mapGeneration = 0;
  bool _isRecoveringMap = false;
  double _currentZoom = _mapZoom;

  late LatLng _currentCenter;

  @override
  void initState() {
    super.initState();
    _currentCenter = widget.initialPosition ?? const LatLng(24.7136, 46.6753);

    if (!kIsWeb) {
      unawaited(
        AppPermissionHelper.requestPermission(
          appPermission: AppPermission.location,
          onGranted: () {},
          onDenied: () {},
          onPermanentlyDenied: () {},
        ),
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () => _searchPlaces(query));
  }

  Future<void> _searchPlaces(String query) async {
    final String trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSearching = false;
        _predictions = <places_sdk.AutocompletePrediction>[];
      });
      return;
    }

    if (mounted) {
      setState(() {
        _isSearching = true;
      });
    }

    try {
      final List<places_sdk.AutocompletePrediction> predictions =
          await _placesService.searchPlaces(trimmedQuery);

      if (!mounted) {
        return;
      }

      setState(() {
        _predictions = predictions;
      });
    } catch (e, _) {
      if (!mounted) {
        return;
      }
      context.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _onPredictionTap(
    places_sdk.AutocompletePrediction prediction,
  ) async {
    FocusScope.of(context).unfocus();

    if (mounted) {
      setState(() {
        _isLoadingDetails = true;
      });
    }

    try {
      final PlaceResult result = await _placesService.getPlaceDetails(
        prediction.placeId,
        includeOpeningHours: widget.includeOpeningHours,
      );

      final LatLng selectedLatLng = LatLng(result.latitude, result.longitude);

      if (!mounted) {
        return;
      }

      setState(() {
        _selectedPlace = result;
        _currentCenter = selectedLatLng;
        _predictions = <places_sdk.AutocompletePrediction>[];
        _searchController.text = result.name;
        _skipNextIdleGeocode = true;
        _hasMapInteraction = true;
        _isLoadingDetails = false;
      });

      _isAnimatingToSearchResult = true;
      try {
        final bool moved = await _moveCameraTo(selectedLatLng, zoom: _mapZoom);
        if (!moved && mounted) {
          context.showWarningSnackBar(message: LocaleKeys.error_happened.tr());
        }
      } finally {
        _isAnimatingToSearchResult = false;
      }
    } catch (e, _) {
      if (!mounted) {
        return;
      }
      context.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingDetails = false;
        });
      }
    }
  }

  Future<void> _onMapTap(LatLng target) async {
    final DateTime? ignoreMapTapUntil = _ignoreMapTapUntil;
    if (ignoreMapTapUntil != null &&
        DateTime.now().isBefore(ignoreMapTapUntil)) {
      return;
    }

    if (kIsWeb &&
        (_searchFocusNode.hasFocus ||
            _predictions.isNotEmpty ||
            _isSearching ||
            _isLoadingDetails)) {
      return;
    }

    if (_predictions.isNotEmpty || _isLoadingDetails) {
      return;
    }

    FocusScope.of(context).unfocus();

    if (!mounted) {
      return;
    }

    setState(() {
      _predictions = <places_sdk.AutocompletePrediction>[];
      _currentCenter = target;
      _hasMapInteraction = true;
    });

    await _moveCameraTo(target, zoom: _mapZoom);
  }

  void _suppressMapTapFromOverlay() {
    _ignoreMapTapUntil = DateTime.now().add(const Duration(milliseconds: 400));
  }

  Future<void> _zoomIn() async {
    final double targetZoom = (_currentZoom + 1).clamp(_minZoom, _maxZoom);
    await _moveCameraTo(_currentCenter, zoom: targetZoom);
  }

  Future<void> _zoomOut() async {
    final double targetZoom = (_currentZoom - 1).clamp(_minZoom, _maxZoom);
    await _moveCameraTo(_currentCenter, zoom: targetZoom);
  }

  Future<void> _goToCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!kIsWeb) {
          await AppPermissionHelper.requestPermission(
            appPermission: AppPermission.location,
          );
        }
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final LatLng target = LatLng(position.latitude, position.longitude);

      if (!mounted) {
        return;
      }

      setState(() {
        _currentCenter = target;
        _predictions = <places_sdk.AutocompletePrediction>[];
        _hasMapInteraction = true;
      });

      await _moveCameraTo(target, zoom: _mapZoom);
    } catch (e, _) {
      if (!mounted) {
        return;
      }
      context.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
    }
  }

  void _onCameraMoveStarted() {
    _hasMapInteraction = true;

    if (_skipNextIdleGeocode && !_isAnimatingToSearchResult) {
      _skipNextIdleGeocode = false;
    }
  }

  void _onCameraMove(CameraPosition position) {
    _currentCenter = position.target;
    _currentZoom = position.zoom;
  }

  Future<void> _onCameraIdle() async {
    if (!mounted) {
      return;
    }

    if (!_hasMapInteraction) {
      return;
    }

    if (_skipNextIdleGeocode) {
      _skipNextIdleGeocode = false;
      return;
    }

    await _reverseGeocodeCenter();
  }

  Future<void> _reverseGeocodeCenter() async {
    final int requestId = ++_reverseGeocodeRequestId;
    final LatLng center = _currentCenter;

    if (mounted) {
      setState(() {
        _isReverseGeocoding = true;
      });
    }

    try {
      final String fallbackCoordinates =
          '${center.latitude.toStringAsFixed(5)}, ${center.longitude.toStringAsFixed(5)}';

      String name;
      String address;

      if (kIsWeb) {
        final WebGeocodingResult? webResult = await reverseGeocodeWeb(
          center.latitude,
          center.longitude,
        );

        if (!mounted || requestId != _reverseGeocodeRequestId) {
          return;
        }

        final String? placeId = webResult?.placeId?.trim();
        if (widget.includeOpeningHours &&
            placeId != null &&
            placeId.isNotEmpty) {
          try {
            final PlaceResult fullResult = await _placesService.getPlaceDetails(
              placeId,
              includeOpeningHours: true,
            );

            if (!mounted || requestId != _reverseGeocodeRequestId) {
              return;
            }

            setState(() {
              _selectedPlace = fullResult;
            });

            return;
          } catch (e, _) {}
        }

        name = (webResult?.name.trim().isNotEmpty ?? false)
            ? webResult!.name.trim()
            : fallbackCoordinates;
        address = (webResult?.address.trim().isNotEmpty ?? false)
            ? webResult!.address.trim()
            : name;
      } else {
        final String? placeId = await _placesService.getPlaceIdFromLatLng(
          center.latitude,
          center.longitude,
        );

        if (!mounted || requestId != _reverseGeocodeRequestId) {
          return;
        }

        final String? trimmedPlaceId = placeId?.trim();
        if (trimmedPlaceId != null && trimmedPlaceId.isNotEmpty) {
          try {
            final PlaceResult fullResult = await _placesService.getPlaceDetails(
              trimmedPlaceId,
              includeOpeningHours: widget.includeOpeningHours,
            );

            if (!mounted || requestId != _reverseGeocodeRequestId) {
              return;
            }

            setState(() {
              _selectedPlace = fullResult;
            });

            return;
          } catch (e, _) {}
        }

        final List<Placemark> placemarks = await placemarkFromCoordinates(
          center.latitude,
          center.longitude,
        );

        if (!mounted || requestId != _reverseGeocodeRequestId) {
          return;
        }

        final Placemark? placemark = placemarks.isNotEmpty
            ? placemarks.first
            : null;

        name = (placemark?.name?.trim().isNotEmpty ?? false)
            ? placemark!.name!.trim()
            : (placemark?.street?.trim().isNotEmpty ?? false)
            ? placemark!.street!.trim()
            : fallbackCoordinates;

        address =
            <String?>[
                  placemark?.street,
                  placemark?.locality,
                  placemark?.administrativeArea,
                  placemark?.country,
                ]
                .whereType<String>()
                .where((String s) => s.trim().isNotEmpty)
                .join(', ');

        if (address.isEmpty) {
          address = name;
        }
      }

      if (!mounted || requestId != _reverseGeocodeRequestId) {
        return;
      }

      setState(() {
        _selectedPlace = PlaceResult(
          placeId:
              'latlng_${center.latitude.toStringAsFixed(7)}_${center.longitude.toStringAsFixed(7)}',
          name: name,
          address: address.isNotEmpty ? address : name,
          latitude: center.latitude,
          longitude: center.longitude,
        );
      });
    } finally {
      if (mounted && requestId == _reverseGeocodeRequestId) {
        setState(() {
          _isReverseGeocoding = false;
        });
      }
    }
  }

  Future<void> _confirmSelection() async {
    final PlaceResult? selectedPlace = _selectedPlace;
    if (selectedPlace == null) {
      context.showWarningSnackBar(message: LocaleKeys.pick_the_place.tr());
      return;
    }

    final FutureOr<void> Function(PlaceResult result)? onConfirmed =
        widget.onConfirmed;
    if (onConfirmed != null) {
      await onConfirmed(selectedPlace);
      return;
    }

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop(selectedPlace);
  }

  bool _isValidLatLng(LatLng point) {
    final double lat = point.latitude;
    final double lng = point.longitude;
    return lat.isFinite &&
        lng.isFinite &&
        !lat.isNaN &&
        !lng.isNaN &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180;
  }

  Future<GoogleMapController?> _waitForMapController() async {
    if (_mapController != null) {
      await _waitForWebMapWarmup();
      return _mapController;
    }

    try {
      await _mapCreatedCompleter.future.timeout(const Duration(seconds: 2));
    } catch (_) {}

    await _waitForWebMapWarmup();
    return _mapController;
  }

  Future<void> _waitForWebMapWarmup() async {
    if (!kIsWeb) {
      return;
    }

    final DateTime? createdAt = _mapCreatedAt;
    if (createdAt == null) {
      return;
    }

    final int elapsed = DateTime.now().difference(createdAt).inMilliseconds;
    const int warmupMs = 350;
    if (elapsed < warmupMs) {
      await Future<void>.delayed(Duration(milliseconds: warmupMs - elapsed));
    }
  }

  Future<bool> _moveCameraTo(LatLng target, {required double zoom}) async {
    final Completer<bool> result = Completer<bool>();

    _cameraCommandQueue = _cameraCommandQueue
        .then((_) async {
          final bool moved = await _moveCameraToInternal(target, zoom: zoom);
          if (!result.isCompleted) {
            result.complete(moved);
          }
        })
        .catchError((Object _, StackTrace _) {
          if (!result.isCompleted) {
            result.complete(false);
          }
        });

    return result.future;
  }

  Future<bool> _moveCameraToInternal(
    LatLng target, {
    required double zoom,
  }) async {
    if (!_isValidLatLng(target)) {
      return false;
    }

    final GoogleMapController? controller = await _waitForMapController();
    if (controller == null) {
      return false;
    }

    final CameraUpdate update = CameraUpdate.newLatLngZoom(
      LatLng(target.latitude, target.longitude),
      zoom,
    );

    if (kIsWeb) {
      try {
        await controller.moveCamera(update);
        _currentZoom = zoom;
        return true;
      } catch (_) {
        try {
          await Future<void>.delayed(const Duration(milliseconds: 600));
          final GoogleMapController? retryController =
              await _waitForMapController();
          if (retryController == null) {
            return false;
          }
          final CameraUpdate retryUpdate = CameraUpdate.newLatLngZoom(
            LatLng(target.latitude, target.longitude),
            zoom,
          );
          await retryController.moveCamera(retryUpdate);
          _currentZoom = zoom;
          return true;
        } catch (_) {
          return _recoverMapAndMove(target, zoom: zoom);
        }
      }
    }

    try {
      await controller.animateCamera(update);
      _currentZoom = zoom;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _recoverMapAndMove(LatLng target, {required double zoom}) async {
    if (!kIsWeb || _isRecoveringMap || !mounted || !_isValidLatLng(target)) {
      return false;
    }

    _isRecoveringMap = true;
    try {
      _mapCreatedCompleter = Completer<void>();
      _mapController = null;
      _mapCreatedAt = null;

      if (mounted) {
        setState(() {
          _mapGeneration += 1;
          _currentCenter = target;
          _currentZoom = zoom;
        });
      }

      try {
        await _mapCreatedCompleter.future.timeout(const Duration(seconds: 3));
      } catch (_) {
        return false;
      }

      final GoogleMapController? recoveredController =
          await _waitForMapController();
      if (recoveredController == null) {
        return false;
      }

      try {
        final CameraUpdate recoveredUpdate = CameraUpdate.newLatLngZoom(
          LatLng(target.latitude, target.longitude),
          zoom,
        );
        await recoveredController.moveCamera(recoveredUpdate);
        _currentZoom = zoom;
        return true;
      } catch (_) {
        return false;
      }
    } finally {
      _isRecoveringMap = false;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(LocaleKeys.pick_the_place.tr())),
    body: Stack(
      children: <Widget>[
        // Full-screen map
        GoogleMap(
          key: ValueKey<int>(_mapGeneration),
          initialCameraPosition: CameraPosition(
            target: _currentCenter,
            zoom: _currentZoom,
          ),
          onMapCreated: (GoogleMapController controller) {
            _mapController = controller;
            _mapCreatedAt = DateTime.now();
            if (!_mapCreatedCompleter.isCompleted) {
              _mapCreatedCompleter.complete();
            }
          },
          onTap: _onMapTap,
          onCameraMoveStarted: _onCameraMoveStarted,
          onCameraMove: _onCameraMove,
          onCameraIdle: _onCameraIdle,
          markers: const <Marker>{},
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          mapToolbarEnabled: true,
          zoomControlsEnabled: false,
          zoomGesturesEnabled: true,
          webGestureHandling: kIsWeb ? WebGestureHandling.cooperative : null,
        ),
        Positioned(
          key: const ValueKey<String>('place_picker_actions'),
          top: 84,
          right: 12,
          child: _WebMapOverlayPointerInterceptor(
            child: SafeArea(
              child: IgnorePointer(
                ignoring: _predictions.isNotEmpty,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 120),
                  opacity: _predictions.isEmpty ? 1 : 0,
                  child: Column(
                    children: <Widget>[
                      _MapActionButton(
                        icon: Icons.my_location,
                        onTapDown: _suppressMapTapFromOverlay,
                        onPressed: () {
                          _suppressMapTapFromOverlay();
                          unawaited(_goToCurrentLocation());
                        },
                      ),
                      const SizedBox(height: 8),
                      _MapActionButton(
                        icon: Icons.add,
                        onTapDown: _suppressMapTapFromOverlay,
                        onPressed: () {
                          _suppressMapTapFromOverlay();
                          unawaited(_zoomIn());
                        },
                      ),
                      const SizedBox(height: 8),
                      _MapActionButton(
                        icon: Icons.remove,
                        onTapDown: _suppressMapTapFromOverlay,
                        onPressed: () {
                          _suppressMapTapFromOverlay();
                          unawaited(_zoomOut());
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  transform: Matrix4.translationValues(0, -_pinTipOffset, 0),
                  child: Icon(
                    Icons.location_pin,
                    size: _pinIconSize,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                if (_isReverseGeocoding)
                  Transform.translate(
                    offset: const Offset(0, 24),
                    child: const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Floating search bar at top
        Positioned(
          key: const ValueKey<String>('place_picker_search'),
          top: 12,
          left: 12,
          right: 12,
          child: _WebMapOverlayPointerInterceptor(
            child: SafeArea(
              child: BorderlessTextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                textInputAction: TextInputAction.search,
                onChanged: _onSearchChanged,
                hintText: LocaleKeys.search.tr(),
                prefixWidget: const Icon(Icons.search),
                suffixWidget: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : _searchController.text.trim().isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
              ),
            ),
          ),
        ),
        // Predictions dropdown below search
        if (_predictions.isNotEmpty)
          Positioned(
            top: 70,
            left: 12,
            right: 12,
            child: _WebMapOverlayPointerInterceptor(
              child: Material(
                borderRadius: BorderRadius.circular(12),
                elevation: 6,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _predictions.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (BuildContext context, int index) {
                      final places_sdk.AutocompletePrediction prediction =
                          _predictions[index];
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.place_outlined),
                        title: Text(prediction.primaryText),
                        subtitle: prediction.secondaryText.trim().isEmpty
                            ? null
                            : Text(prediction.secondaryText),
                        onTap: () => _onPredictionTap(prediction),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        // Loading overlay
        if (_isLoadingDetails)
          Positioned.fill(
            child: _WebMapOverlayPointerInterceptor(
              child: ColoredBox(
                color: Theme.of(
                  context,
                ).colorScheme.scrim.withValues(alpha: 0.1),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
          ),
        // Selected place card at bottom
        if (_selectedPlace != null)
          Align(
            alignment: Alignment.bottomCenter,
            child: _WebMapOverlayPointerInterceptor(
              child: _SelectedPlaceCard(
                place: _selectedPlace!,
                onConfirm: () {
                  _suppressMapTapFromOverlay();
                  unawaited(_confirmSelection());
                },
              ),
            ),
          ),
      ],
    ),
  );
}

class _WebMapOverlayPointerInterceptor extends StatelessWidget {
  const _WebMapOverlayPointerInterceptor({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return child;
    }

    return PointerInterceptor(child: child);
  }
}

class _SelectedPlaceCard extends StatelessWidget {
  const _SelectedPlaceCard({required this.place, required this.onConfirm});

  final PlaceResult place;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      minimum: const EdgeInsets.all(12),
      child: Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                place.name,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (place.address.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  place.address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onConfirm,
                  child: Text(LocaleKeys.confirm.tr()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.onPressed,
    this.onTapDown,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final VoidCallback? onTapDown;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surface,
      shape: const CircleBorder(),
      elevation: 5,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTapDown: (_) => onTapDown?.call(),
        onTap: onPressed,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: colorScheme.onSurface),
        ),
      ),
    );
  }
}
