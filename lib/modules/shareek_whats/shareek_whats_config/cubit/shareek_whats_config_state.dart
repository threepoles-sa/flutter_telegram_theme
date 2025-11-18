import 'package:country_picker/country_picker.dart';

/// State for ShareekWhats configuration form (host-side)
class ShareekWhatsConfigState {
  final Country selectedCountry;
  final String phoneNumber;

  ShareekWhatsConfigState({
    required this.selectedCountry,
    this.phoneNumber = '',
  });

  ShareekWhatsConfigState copyWith({
    Country? selectedCountry,
    String? phoneNumber,
  }) => ShareekWhatsConfigState(
      selectedCountry: selectedCountry ?? this.selectedCountry,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
}
