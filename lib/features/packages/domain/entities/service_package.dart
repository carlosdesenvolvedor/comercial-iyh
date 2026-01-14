
import 'package:cloud_firestore/cloud_firestore.dart';

class ServicePackage {
  final String id;
  final String name;
  final String description;
  final double price;
  final bool isRecurring;
  final String frequency; // 'MONTHLY', 'YEARLY', 'ONE_TIME'
  final DateTime createdAt;

  ServicePackage({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.isRecurring,
    this.frequency = 'ONE_TIME',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'isRecurring': isRecurring,
      'frequency': frequency,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ServicePackage.fromJson(Map<String, dynamic> json) {
    return ServicePackage(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      isRecurring: json['isRecurring'] as bool,
      frequency: json['frequency'] as String? ?? 'ONE_TIME',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  ServicePackage copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    bool? isRecurring,
    String? frequency,
    DateTime? createdAt,
  }) {
    return ServicePackage(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      isRecurring: isRecurring ?? this.isRecurring,
      frequency: frequency ?? this.frequency,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
