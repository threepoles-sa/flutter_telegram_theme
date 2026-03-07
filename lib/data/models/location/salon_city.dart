class SalonCity {
  const SalonCity({required this.id, required this.name, this.nameAr});

  factory SalonCity.fromJson(Map<String, dynamic> json) => SalonCity(
    id: (json['id'] ?? '').toString(),
    name: (json['name'] ?? json['name_en'] ?? '').toString(),
    nameAr: json['name_ar']?.toString(),
  );

  final String id;
  final String name;
  final String? nameAr;

  String localizedName(String languageCode) =>
      languageCode == 'ar' && (nameAr?.isNotEmpty ?? false) ? nameAr! : name;
}
