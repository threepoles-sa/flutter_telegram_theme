class SalonNeighborhood {
  const SalonNeighborhood({
    required this.id,
    required this.name,
    this.nameAr,
    this.cityId,
  });

  factory SalonNeighborhood.fromJson(Map<String, dynamic> json) =>
      SalonNeighborhood(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? json['name_en'] ?? '').toString(),
        nameAr: json['name_ar']?.toString(),
        cityId: json['city_id']?.toString(),
      );

  final String id;
  final String name;
  final String? nameAr;
  final String? cityId;

  String localizedName(String languageCode) =>
      languageCode == 'ar' && (nameAr?.isNotEmpty ?? false) ? nameAr! : name;
}
