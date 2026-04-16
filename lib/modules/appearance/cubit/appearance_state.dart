part of 'appearance_cubit.dart';

enum PlaceValidationStatus { initial, loading, valid, invalid, error }

enum ColorSource { picker, suggested1, suggested2 }

class AppearanceState extends Equatable {
  const AppearanceState({
    this.settings = AppearanceSettings.empty,
    this.originalSettings = AppearanceSettings.empty,
    this.pendingLogoImage,
    this.pendingGalleryImages = const <PlatformFile>[],
    this.removedGalleryIds = const <String>[],
    this.requestStatus = RequestStatus.initial,
    this.saveStatus = RequestStatus.initial,
    this.errorMessage,
    this.placeValidationStatus = PlaceValidationStatus.initial,
    this.placeError,
    this.validatedPlaceName,
    this.suggestedColors = const <Color>[],
    this.pickerColor = const Color(0xFF6E8381),
    this.selectedColorSource = ColorSource.picker,
    this.isExtractingColors = false,
  });

  final AppearanceSettings settings;
  final AppearanceSettings originalSettings;
  final PlatformFile? pendingLogoImage;
  final List<PlatformFile> pendingGalleryImages;
  final List<String> removedGalleryIds;
  final RequestStatus requestStatus;
  final RequestStatus saveStatus;
  final String? errorMessage;
  final PlaceValidationStatus placeValidationStatus;
  final String? placeError;
  final String? validatedPlaceName;
  final List<Color> suggestedColors;
  final Color pickerColor;
  final ColorSource selectedColorSource;
  final bool isExtractingColors;

  bool get hasChanges {
    if (pendingLogoImage != null) {
      return true;
    }
    if (pendingGalleryImages.isNotEmpty) {
      return true;
    }
    if (removedGalleryIds.isNotEmpty) {
      return true;
    }
    if (settings.welcomeText != originalSettings.welcomeText) {
      return true;
    }
    if (settings.themeColor != originalSettings.themeColor) {
      return true;
    }
    if (settings.googlePlaceId != originalSettings.googlePlaceId) {
      return true;
    }
    if (settings.galleryAttributes != originalSettings.galleryAttributes) {
      return true;
    }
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
    List<String>? removedGalleryIds,
    RequestStatus? requestStatus,
    RequestStatus? saveStatus,
    String? errorMessage,
    PlaceValidationStatus? placeValidationStatus,
    String? placeError,
    String? validatedPlaceName,
    List<Color>? suggestedColors,
    Color? pickerColor,
    ColorSource? selectedColorSource,
    bool? isExtractingColors,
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
    validatedPlaceName: clearPlaceError
        ? null
        : (validatedPlaceName ?? this.validatedPlaceName),
    suggestedColors: suggestedColors ?? this.suggestedColors,
    pickerColor: pickerColor ?? this.pickerColor,
    selectedColorSource: selectedColorSource ?? this.selectedColorSource,
    isExtractingColors: isExtractingColors ?? this.isExtractingColors,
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
    suggestedColors,
    pickerColor,
    selectedColorSource,
    isExtractingColors,
  ];
}
