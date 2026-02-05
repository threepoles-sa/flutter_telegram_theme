part of 'appearance_cubit.dart';

enum PlaceValidationStatus { initial, loading, valid, invalid, error }

class AppearanceState extends Equatable {
  const AppearanceState({
    this.settings = AppearanceSettings.empty,
    this.originalSettings = AppearanceSettings.empty,
    this.pendingLogoImage,
    this.pendingGalleryImages = const <PlatformFile>[],
    this.removedGalleryIds = const <int>[],
    this.requestStatus = RequestStatus.initial,
    this.saveStatus = RequestStatus.initial,
    this.errorMessage,
    this.placeValidationStatus = PlaceValidationStatus.initial,
    this.placeError,
    this.validatedPlaceName,
  });

  final AppearanceSettings settings;
  final AppearanceSettings originalSettings;
  final PlatformFile? pendingLogoImage;
  final List<PlatformFile> pendingGalleryImages;
  final List<int> removedGalleryIds;
  final RequestStatus requestStatus;
  final RequestStatus saveStatus;
  final String? errorMessage;
  final PlaceValidationStatus placeValidationStatus;
  final String? placeError;
  final String? validatedPlaceName;

  bool get hasChanges {
    if (pendingLogoImage != null) return true;
    if (pendingGalleryImages.isNotEmpty) return true;
    if (removedGalleryIds.isNotEmpty) return true;
    if (settings.welcomeText != originalSettings.welcomeText) return true;
    if (settings.themeColor != originalSettings.themeColor) return true;
    if (settings.googlePlaceId != originalSettings.googlePlaceId) return true;
    return false;
  }

  List<SalonAttribute> get activeGalleryAttributes => settings.galleryAttributes
      .where(
        (SalonAttribute attr) =>
            attr.id == null || !removedGalleryIds.contains(attr.id),
      )
      .toList();

  AppearanceState copyWith({
    AppearanceSettings? settings,
    AppearanceSettings? originalSettings,
    PlatformFile? pendingLogoImage,
    List<PlatformFile>? pendingGalleryImages,
    List<int>? removedGalleryIds,
    RequestStatus? requestStatus,
    RequestStatus? saveStatus,
    String? errorMessage,
    PlaceValidationStatus? placeValidationStatus,
    String? placeError,
    String? validatedPlaceName,
    bool clearPendingLogoImage = false,
    bool clearErrorMessage = false,
    bool clearPlaceError = false,
  }) => AppearanceState(
    settings: settings ?? this.settings,
    originalSettings: originalSettings ?? this.originalSettings,
    pendingLogoImage: clearPendingLogoImage
        ? null
        : (pendingLogoImage ?? this.pendingLogoImage),
    pendingGalleryImages: pendingGalleryImages ?? this.pendingGalleryImages,
    removedGalleryIds: removedGalleryIds ?? this.removedGalleryIds,
    requestStatus: requestStatus ?? this.requestStatus,
    saveStatus: saveStatus ?? this.saveStatus,
    errorMessage: clearErrorMessage
        ? null
        : (errorMessage ?? this.errorMessage),
    placeValidationStatus: placeValidationStatus ?? this.placeValidationStatus,
    placeError: clearPlaceError ? null : (placeError ?? this.placeError),
    validatedPlaceName: clearPlaceError ? null : (validatedPlaceName ?? this.validatedPlaceName),
  );

  @override
  List<Object?> get props => <Object?>[
    settings,
    originalSettings,
    pendingLogoImage,
    pendingGalleryImages,
    removedGalleryIds,
    requestStatus,
    saveStatus,
    errorMessage,
    placeValidationStatus,
    placeError,
    validatedPlaceName,
  ];
}
