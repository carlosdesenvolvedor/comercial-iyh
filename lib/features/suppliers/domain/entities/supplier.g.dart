// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supplier.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Supplier _$SupplierFromJson(Map<String, dynamic> json) => _Supplier(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      cnpj: json['cnpj'] as String,
      address:
          SupplierAddress.fromJson(json['address'] as Map<String, dynamic>),
      contactPerson: json['contact_person'] as String,
      email: json['email'] as String,
      minOrderValue: (json['min_order_value'] as num).toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$SupplierToJson(_Supplier instance) => <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'cnpj': instance.cnpj,
      'address': instance.address.toJson(),
      'contact_person': instance.contactPerson,
      'email': instance.email,
      'min_order_value': instance.minOrderValue,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_SupplierAddress _$SupplierAddressFromJson(Map<String, dynamic> json) =>
    _SupplierAddress(
      street: json['street'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      zip: json['zip'] as String,
    );

Map<String, dynamic> _$SupplierAddressToJson(_SupplierAddress instance) =>
    <String, dynamic>{
      'street': instance.street,
      'city': instance.city,
      'state': instance.state,
      'zip': instance.zip,
    };
