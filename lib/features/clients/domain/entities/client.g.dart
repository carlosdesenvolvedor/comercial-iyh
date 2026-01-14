// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Client _$ClientFromJson(Map<String, dynamic> json) => _Client(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      cnpj: json['cnpj'] as String,
      address: ClientAddress.fromJson(json['address'] as Map<String, dynamic>),
      contactPerson: json['contact_person'] as String,
      email: json['email'] as String,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ClientToJson(_Client instance) => <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'cnpj': instance.cnpj,
      'address': instance.address.toJson(),
      'contact_person': instance.contactPerson,
      'email': instance.email,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_ClientAddress _$ClientAddressFromJson(Map<String, dynamic> json) =>
    _ClientAddress(
      street: json['street'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      zip: json['zip'] as String,
    );

Map<String, dynamic> _$ClientAddressToJson(_ClientAddress instance) =>
    <String, dynamic>{
      'street': instance.street,
      'city': instance.city,
      'state': instance.state,
      'zip': instance.zip,
    };
