import 'dart:ui';

import 'package:equatable/equatable.dart';

class AppearanceSettings extends Equatable {
  const AppearanceSettings({
    this.logoUrl,
    this.themeColor,
    this.welcomeText,
    this.galleryImages = const <String>[],
  });

  final String? logoUrl;
  final Color? themeColor;
  final String? welcomeText;
  final List<String> galleryImages;

  AppearanceSettings copyWith({
    String? logoUrl,
    Color? themeColor,
    String? welcomeText,
    List<String>? galleryImages,
  }) => AppearanceSettings(
    logoUrl: logoUrl ?? this.logoUrl,
    themeColor: themeColor ?? this.themeColor,
    welcomeText: welcomeText ?? this.welcomeText,
    galleryImages: galleryImages ?? this.galleryImages,
  );

  static const AppearanceSettings empty = AppearanceSettings();

  factory AppearanceSettings.mock() => const AppearanceSettings(
    logoUrl: null,
    themeColor: Color(0xFF008080), // Teal / kPrimaryColor
    welcomeText: 'Welcome to our salon!',
    galleryImages: <String>[
      'https://via.placeholder.com/150',
      'https://via.placeholder.com/150',
      'https://via.placeholder.com/150',
      'https://via.placeholder.com/150',
      'https://via.placeholder.com/150',
    ],
  );

  @override
  List<Object?> get props => <Object?>[
    logoUrl,
    themeColor,
    welcomeText,
    galleryImages,
  ];
}
