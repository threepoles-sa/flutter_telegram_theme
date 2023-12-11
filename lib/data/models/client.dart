import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/client.freezed.dart';

part 'client.g.dart';

@unfreezed
class Client with _$Client {
  factory Client({
    String? id,
    String? name,
    String? phoneNumber,
  }) = _Client;

  factory Client.fromJson(Map<String, dynamic> json) => _$ClientFromJson(json);
}
