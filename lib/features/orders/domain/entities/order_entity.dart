
import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderStatus {
  pending,
  processing,
  shipped,
  delivered,
  canceled
}

class OrderItem {
  final String productId;
  final String productName;
  final double quantity;

  final double unitPrice;
  final double total;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.total,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'total': total,
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
    );
  }
}


// Phase 4 Enums
// ANALYSIS, SHOPPING, FINISHED, DELIVERY_ROUTE, DELIVERED_1
// We'll keep using String for status in Entity to allow flexibility, but define constants.

class OrderEntity {
  final String id;
  final String? quoteId;
  final String clientId;
  final String clientName;
  final List<OrderItem> items;
  final double totalValue;
  final String status;
  final DateTime createdAt;
  final DateTime? deliveryDate;
  
  // Phase 4 New Fields
  final DateTime? budgetDate; // Inherited from Quote
  final DateTime? restockDate;
  final DateTime? periodClosingDate;
  final List<String> attachmentUrls;
  final String? paymentMethod;
  final double? costValue; // For Profit Calculation

  OrderEntity({
    required this.id,
    this.quoteId,
    required this.clientId,
    required this.clientName,
    required this.items,
    required this.totalValue,
    required this.status,
    required this.createdAt,
    this.deliveryDate,
    this.budgetDate,
    this.restockDate,
    this.periodClosingDate,
    this.attachmentUrls = const [],
    this.paymentMethod,
    this.costValue,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quoteId': quoteId,
      'clientId': clientId,
      'clientName': clientName,
      'items': items.map((e) => e.toJson()).toList(),
      'totalValue': totalValue,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'deliveryDate': deliveryDate != null ? Timestamp.fromDate(deliveryDate!) : null,
      'budgetDate': budgetDate != null ? Timestamp.fromDate(budgetDate!) : null,
      'restockDate': restockDate != null ? Timestamp.fromDate(restockDate!) : null,
      'periodClosingDate': periodClosingDate != null ? Timestamp.fromDate(periodClosingDate!) : null,
      'attachmentUrls': attachmentUrls,
      'paymentMethod': paymentMethod,
      'costValue': costValue,
    };
  }

  factory OrderEntity.fromJson(Map<String, dynamic> json) {
    return OrderEntity(
      id: json['id'] as String,
      quoteId: json['quoteId'] as String?,
      clientId: json['clientId'] as String,
      clientName: json['clientName'] as String? ?? 'Desconhecido',
      items: (json['items'] as List<dynamic>)
          .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalValue: (json['totalValue'] as num).toDouble(),
      status: json['status'] as String,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      deliveryDate: (json['deliveryDate'] as Timestamp?)?.toDate(),
      budgetDate: (json['budgetDate'] as Timestamp?)?.toDate(),
      restockDate: (json['restockDate'] as Timestamp?)?.toDate(),
      periodClosingDate: (json['periodClosingDate'] as Timestamp?)?.toDate(),
      attachmentUrls: (json['attachmentUrls'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      paymentMethod: json['paymentMethod'] as String?,
      costValue: (json['costValue'] as num?)?.toDouble(),
    );
  }

  OrderEntity copyWith({
    String? id,
    String? quoteId,
    String? clientId,
    String? clientName,
    List<OrderItem>? items,
    double? totalValue,
    String? status,
    DateTime? createdAt,
    DateTime? deliveryDate,
    DateTime? budgetDate,
    DateTime? restockDate,
    DateTime? periodClosingDate,
    List<String>? attachmentUrls,
    String? paymentMethod,
    double? costValue,
  }) {
    return OrderEntity(
      id: id ?? this.id,
      quoteId: quoteId ?? this.quoteId,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      items: items ?? this.items,
      totalValue: totalValue ?? this.totalValue,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      budgetDate: budgetDate ?? this.budgetDate,
      restockDate: restockDate ?? this.restockDate,
      periodClosingDate: periodClosingDate ?? this.periodClosingDate,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      costValue: costValue ?? this.costValue,
    );
  }
}

