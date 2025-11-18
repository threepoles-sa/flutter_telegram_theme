import 'package:country_picker/country_picker.dart';

/// State for ShareekWhats configuration form (host-side)
class ShareekWhatsConfigState {
  final Country selectedCountry;
  final String phoneNumber;
  final bool isLoading;

  ShareekWhatsConfigState({
    required this.selectedCountry,
    this.phoneNumber = '',
    this.isLoading = false,
  });

  ShareekWhatsConfigState copyWith({
    Country? selectedCountry,
    String? phoneNumber,
    bool? isLoading,
  }) => ShareekWhatsConfigState(
      selectedCountry: selectedCountry ?? this.selectedCountry,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isLoading: isLoading ?? this.isLoading,
    );
}
