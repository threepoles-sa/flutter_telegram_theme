class ServiceType {
  final String id;
  String nameAr;
  String nameEn;

  ServiceType({required this.id, required this.nameAr, required this.nameEn});

  factory ServiceType.fromFirestore(Map<String, dynamic> map) => ServiceType(
        id: map['id'],
        nameAr: map['ar'],
        nameEn: map['en'],
      );

  // factory ServiceType.byName(String name){
  //
  //   Get.deviceLocale!.languageCode == 'ar' ? name_ar : name_en;
  //
  //   return ServiceType(
  //       id: doc.id,
  //       name_ar: doc.data()['ar'],
  //       name_en: doc.data()['en'],
  //     );
  // }

  String getName(String local) {
    return local == 'ar' ? nameAr : nameEn;
  }

  @override
  String toString() {
    return 'Service(id: $id, name_ar: $nameAr, name_en: $nameEn)';
  }
}
