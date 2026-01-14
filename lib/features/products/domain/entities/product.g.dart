// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Product _$ProductFromJson(Map<String, dynamic> json) => _Product(
      id: json['id'] as String,
      code: json['code'] as String,
      description: json['description'] as String,
      model: json['model'] as String,
      brand: json['brand'] as String,
      costPrice: (json['cost_price'] as num).toDouble(),
      margin: (json['margin'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
      marketAverage: (json['market_average'] as num).toDouble(),
      expectedProfit: (json['expected_profit'] as num).toDouble(),
      category: json['category'] as String,
      supplierId: json['supplier_id'] as String,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['image_url'] as String?,
    );

Map<String, dynamic> _$ProductToJson(_Product instance) => <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'description': instance.description,
      'model': instance.model,
      'brand': instance.brand,
      'cost_price': instance.costPrice,
      'margin': instance.margin,
      'total_price': instance.totalPrice,
      'market_average': instance.marketAverage,
      'expected_profit': instance.expectedProfit,
      'category': instance.category,
      'supplier_id': instance.supplierId,
      'quantity': instance.quantity,
      'image_url': instance.imageUrl,
    };
