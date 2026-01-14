
import 'package:freezed_annotation/freezed_annotation.dart';


part 'supplier.freezed.dart';
part 'supplier.g.dart';

@freezed
abstract class Supplier with _$Supplier {
  @JsonSerializable(explicitToJson: true)
  const factory Supplier({
    required String id,
    required String code,
    required String name,
    required String cnpj,
    required SupplierAddress address,
    @JsonKey(name: 'contact_person') required String contactPerson,
    required String email,
    @JsonKey(name: 'min_order_value') required double minOrderValue,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Supplier;

  factory Supplier.fromJson(Map<String, dynamic> json) => _$SupplierFromJson(json);
}

@freezed
abstract class SupplierAddress with _$SupplierAddress {
  const factory SupplierAddress({
    required String street,
    required String city,
    required String state,
    required String zip,
  }) = _SupplierAddress;

  factory SupplierAddress.fromJson(Map<String, dynamic> json) => _$SupplierAddressFromJson(json);
}
