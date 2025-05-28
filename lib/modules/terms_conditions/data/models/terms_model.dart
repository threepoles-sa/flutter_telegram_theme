import 'package:salon_template/modules/terms_conditions/data/models/terms_section_model.dart';

class TermsModel {
  final List<TermsSection> sections;
  final DateTime lastUpdated;

  const TermsModel({
    required this.sections,
    required this.lastUpdated,
  });

  factory TermsModel.fromJson(Map<String, dynamic> json) => TermsModel(
        sections: (json['sections'] as List<dynamic>?)
                ?.map((section) => TermsSection.fromJson(section))
                .toList() ??
            <TermsSection>[],
        lastUpdated: DateTime.parse(
          json['last_updated'] ?? DateTime.now().toIso8601String(),
        ),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'sections':
            sections.map((TermsSection section) => section.toJson()).toList(),
        'last_updated': lastUpdated.toIso8601String(),
      };
}
