import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/supplier.freezed.dart';

part 'supplier.g.dart';

@freezed
class Supplier with _$Supplier {
  const factory Supplier({
    required String name,
    required String phoneNumber,
    String? id,
  }) = _Supplier;

  const Supplier._();

  factory Supplier.fromJson(Map<String, dynamic> json) =>
      _$SupplierFromJson(json);

  factory Supplier.fromResponse(Map<String, dynamic> map) {
    final Map<String, dynamic> attributes = map['attributes'];
    return Supplier(
      id: map['id'].toString(),
      name: attributes['suppliers_name'].toString(),
      phoneNumber: attributes['phone_numbers'].toString(),
    );
  }
}
