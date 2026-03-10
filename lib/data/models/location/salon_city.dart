class SalonCity {
  const SalonCity({required this.id, required this.name, this.nameAr});

  factory SalonCity.fromJson(Map<String, dynamic> json) {
    // handle JSON:API style where data may be nested under 'attributes'.
    final Map<String, dynamic> attrs = json['attributes'] is Map
        ? Map<String, dynamic>.from(json['attributes'])
        : json;
    return SalonCity(
      id: (json['id'] ?? attrs['id'] ?? '').toString(),
      name: (attrs['name'] ?? attrs['name_en'] ?? '').toString(),
      nameAr: attrs['name_ar']?.toString(),
    );
  }

  final String id;
  final String name;
  final String? nameAr;

  String localizedName(String languageCode) =>
      languageCode == 'ar' && (nameAr?.isNotEmpty ?? false) ? nameAr! : name;
}
