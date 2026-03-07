class SalonNeighborhood {
  const SalonNeighborhood({
    required this.id,
    required this.name,
    this.nameAr,
    this.cityId,
  });

  factory SalonNeighborhood.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> attrs = json['attributes'] is Map
        ? Map<String, dynamic>.from(json['attributes'])
        : json;
    return SalonNeighborhood(
      id: (json['id'] ?? attrs['id'] ?? '').toString(),
      name: (attrs['name'] ?? attrs['name_en'] ?? '').toString(),
      nameAr: attrs['name_ar']?.toString(),
      cityId: attrs['city_id']?.toString(),
    );
  }

  final String id;
  final String name;
  final String? nameAr;
  final String? cityId;

  String localizedName(String languageCode) =>
      languageCode == 'ar' && (nameAr?.isNotEmpty ?? false) ? nameAr! : name;
}
