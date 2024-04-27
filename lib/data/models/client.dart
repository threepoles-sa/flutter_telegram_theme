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

  const Client._();

  factory Client.fromJson(Map<String, dynamic> json) => _$ClientFromJson(json);

  // Create a Client object from a JSON object (Without `attributes` map)
  factory Client.fromResponse(Map<String, dynamic> response) => Client(
        id: response['id'].toString(),
        name: response['first_name'],
        phoneNumber: response['phone_number'],
      );

  // Create a JSON object from a Client object with `attributes` map
  factory Client.fromAttributesResponse(Map<String, dynamic> response) {
    final Map<String, dynamic> attributes = response['attributes'];
    return Client(
      id: response['id'].toString(),
      name: attributes['first_name'],
      phoneNumber: attributes['phone_number'],
    );
  }
}
