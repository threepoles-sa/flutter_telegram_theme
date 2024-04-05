import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/supplier.freezed.dart';

part 'supplier.g.dart';

@freezed
class Supplier with _$Supplier {
  const Supplier._();

  const factory Supplier({
    required String name,
    required String phoneNumber,
    String? id,
  }) = _Supplier;

  factory Supplier.fromJson(Map<String, dynamic> json) =>
      _$SupplierFromJson(json);

  factory Supplier.fromResponse(Map<String, dynamic> map) => Supplier(
        name: map['name'].toString(),
        phoneNumber: map['phone_number'].toString(),
        id: map['id'].toString(),
      );
}
