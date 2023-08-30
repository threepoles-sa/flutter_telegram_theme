class ServiceType {
  final String id;
  final String arName;
  final String enName;

  ServiceType({required this.id, required this.arName, required this.enName});

  String getName(String languageCode) => languageCode == 'ar' ? arName : enName;

  @override
  String toString() {
    return 'ServiceType{id: $id, arName: $arName, enName: $enName}';
  }
}
