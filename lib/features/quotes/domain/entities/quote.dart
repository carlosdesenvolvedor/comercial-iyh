
import 'package:cloud_firestore/cloud_firestore.dart';

// Manual Data Class to bypass build_runner issues
class QuoteItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double total;

  QuoteItem({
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

  factory QuoteItem.fromJson(Map<String, dynamic> json) {
    return QuoteItem(
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Quote {
  final String id;
  final String code;
  final String clientId;
  final String clientName;
  final List<QuoteItem> items;
  final double totalAmount;
  final String? packageId; // Deprecated
  final String? planId;
  final String? planName;
  final String status;
  final DateTime createdAt;
  final DateTime? restockDate;
  final DateTime? periodClosingDate;

  Quote({
    required this.id,
    required this.code,
    required this.clientId,
    required this.clientName,
    required this.items,
    required this.totalAmount,
    this.packageId, // Deprecated, use planId
    this.planId,
    this.planName,
    required this.status,
    required this.createdAt,
    this.restockDate,
    this.periodClosingDate,
  });

  Quote copyWith({
    String? id,
    String? code,
    String? clientId,
    String? clientName,
    List<QuoteItem>? items,
    double? totalAmount,
    String? packageId,
    String? planId,
    String? planName,
    String? status,
    DateTime? createdAt,
    DateTime? restockDate,
    DateTime? periodClosingDate,
  }) {
    return Quote(
      id: id ?? this.id,
      code: code ?? this.code,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      packageId: packageId ?? this.packageId,
      planId: planId ?? this.planId,
      planName: planName ?? this.planName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      restockDate: restockDate ?? this.restockDate,
      periodClosingDate: periodClosingDate ?? this.periodClosingDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'client_id': clientId,
      'client_name': clientName,
      'items': items.map((e) => e.toJson()).toList(),
      'total_budget': totalAmount,
      'package_id': packageId,
      'plan_id': planId,
      'plan_name': planName,
      'status': status,
      'date_budget': Timestamp.fromDate(createdAt),
      'date_restock': restockDate != null ? Timestamp.fromDate(restockDate!) : null,
      'date_closing': periodClosingDate != null ? Timestamp.fromDate(periodClosingDate!) : null,
    };
  }

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      clientId: json['client_id'] as String? ?? '',
      clientName: json['client_name'] as String? ?? '',
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => QuoteItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalAmount: (json['total_budget'] as num?)?.toDouble() ?? 0.0,
      packageId: json['package_id'] as String?,
      planId: json['plan_id'] as String?,
      planName: json['plan_name'] as String?,
      status: json['status'] as String? ?? 'PENDING',
      createdAt: (json['date_budget'] as Timestamp?)?.toDate() ?? DateTime.now(),
      restockDate: (json['date_restock'] as Timestamp?)?.toDate(),
      periodClosingDate: (json['date_closing'] as Timestamp?)?.toDate(),
    );
  }
}

