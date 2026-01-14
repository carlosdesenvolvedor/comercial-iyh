
import 'package:freezed_annotation/freezed_annotation.dart';


part 'client.freezed.dart';
part 'client.g.dart';

@freezed
abstract class Client with _$Client {
  @JsonSerializable(explicitToJson: true)
  const factory Client({
    required String id,
    required String code,
    required String name,
    required String cnpj,
    required ClientAddress address,
    @JsonKey(name: 'contact_person') required String contactPerson,
    required String email,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Client;

  factory Client.fromJson(Map<String, dynamic> json) => _$ClientFromJson(json);
}

@freezed
abstract class ClientAddress with _$ClientAddress {
  const factory ClientAddress({
    required String street,
    required String city,
    required String state,
    required String zip,
  }) = _ClientAddress;

  factory ClientAddress.fromJson(Map<String, dynamic> json) => _$ClientAddressFromJson(json);
}
