part of 'appearance_cubit.dart';

class AppearanceState extends Equatable {
  const AppearanceState({
    this.settings = AppearanceSettings.empty,
    this.logoImage,
    this.galleryImages = const <PlatformFile>[],
    this.requestStatus = RequestStatus.initial,
    this.saveStatus = RequestStatus.initial,
    this.errorMessage,
  });

  final AppearanceSettings settings;
  final PlatformFile? logoImage;
  final List<PlatformFile> galleryImages;
  final RequestStatus requestStatus;
  final RequestStatus saveStatus;
  final String? errorMessage;

  /// Check if there are unsaved changes
  bool get hasChanges =>
      logoImage != null ||
      galleryImages.isNotEmpty ||
      settings != AppearanceSettings.empty;

  AppearanceState copyWith({
    AppearanceSettings? settings,
    PlatformFile? logoImage,
    List<PlatformFile>? galleryImages,
    RequestStatus? requestStatus,
    RequestStatus? saveStatus,
    String? errorMessage,
    bool clearLogoImage = false,
    bool clearErrorMessage = false,
  }) {
    return AppearanceState(
      settings: settings ?? this.settings,
      logoImage: clearLogoImage ? null : (logoImage ?? this.logoImage),
      galleryImages: galleryImages ?? this.galleryImages,
      requestStatus: requestStatus ?? this.requestStatus,
      saveStatus: saveStatus ?? this.saveStatus,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    settings,
    logoImage,
    galleryImages,
    requestStatus,
    saveStatus,
    errorMessage,
  ];
}
