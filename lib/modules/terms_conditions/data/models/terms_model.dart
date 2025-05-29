import 'package:salon_template/modules/terms_conditions/data/models/terms_section_model.dart';

class TermsModel {
  final List<TermsSection> sections;
  final DateTime lastUpdated;
  final String contactEmail;

  const TermsModel({
    required this.sections,
    required this.lastUpdated,
    required this.contactEmail,
  });

  factory TermsModel.fromJson(Map<String, dynamic> json) => TermsModel(
        sections: (json['sections'] as List<dynamic>?)
                ?.map((section) => TermsSection.fromJson(section))
                .toList() ??
            <TermsSection>[],
        lastUpdated: DateTime.parse(
          json['last_updated'] ?? DateTime.now().toIso8601String(),
        ),
        contactEmail: json['contact_email'] ?? '',
      );
}
