
import 'package:equatable/equatable.dart';

class PlanEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String catalogSubtitle; // New field for catalog sub-header
  final double value;
  final List<String> productIds;
  final Map<String, int> productQuantities;
  final DateTime createdAt;

  const PlanEntity({
    required this.id,
    required this.name,
    required this.description,
    this.catalogSubtitle = '', // Default to empty
    required this.value,
    this.productIds = const [],
    this.productQuantities = const {},
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'catalogSubtitle': catalogSubtitle,
      'value': value,
      'productIds': productIds,
      'productQuantities': productQuantities,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PlanEntity.fromJson(Map<String, dynamic> json) {
    return PlanEntity(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      catalogSubtitle: json['catalogSubtitle'] ?? '',
      value: (json['value'] ?? 0.0).toDouble(),
      productIds: List<String>.from(json['productIds'] ?? []),
      productQuantities: Map<String, int>.from(json['productQuantities'] ?? {}),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  PlanEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? catalogSubtitle,
    double? value,
    List<String>? productIds,
    Map<String, int>? productQuantities,
    DateTime? createdAt,
  }) {
    return PlanEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      catalogSubtitle: catalogSubtitle ?? this.catalogSubtitle,
      value: value ?? this.value,
      productIds: productIds ?? this.productIds,
      productQuantities: productQuantities ?? this.productQuantities,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, description, catalogSubtitle, value, productIds, productQuantities, createdAt];
}
