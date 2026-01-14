
import 'package:freezed_annotation/freezed_annotation.dart';

// ignore_for_file: invalid_annotation_target

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required String code,
    required String description,
    required String model,
    required String brand,
    @JsonKey(name: 'cost_price') required double costPrice,
    required double margin,
    @JsonKey(name: 'total_price') required double totalPrice,
    @JsonKey(name: 'market_average') required double marketAverage,
    @JsonKey(name: 'expected_profit') required double expectedProfit,
    required String category,
    @JsonKey(name: 'supplier_id') required String supplierId,
    @Default(0.0) double quantity,
    @JsonKey(name: 'image_url') String? imageUrl,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);
}
