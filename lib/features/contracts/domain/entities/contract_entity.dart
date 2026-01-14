
import 'package:cloud_firestore/cloud_firestore.dart';

class ContractEntity {
  final String id;
  final String clientId;
  final String clientName;
  final String title;
  final String content; // The clauses/text
  final double value;
  final String status; // PENDING, FINALIZED, SIGNED
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime createdAt;
  final DateTime? signedAt;

  ContractEntity({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.title,
    required this.content,
    required this.value,
    required this.status,
    required this.startDate,
    this.endDate,
    required this.createdAt,
    this.signedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientId': clientId,
      'clientName': clientName,
      'title': title,
      'content': content,
      'value': value,
      'status': status,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'signedAt': signedAt != null ? Timestamp.fromDate(signedAt!) : null,
    };
  }

  factory ContractEntity.fromJson(Map<String, dynamic> json) {
    return ContractEntity(
      id: json['id'] as String? ?? '',
      clientId: json['clientId'] as String? ?? '',
      clientName: json['clientName'] as String? ?? 'Desconhecido',
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'PENDING',
      startDate: (json['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (json['endDate'] as Timestamp?)?.toDate(),
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      signedAt: (json['signedAt'] as Timestamp?)?.toDate(),
    );
  }

  ContractEntity copyWith({
    String? id,
    String? clientId,
    String? clientName,
    String? title,
    String? content,
    double? value,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    DateTime? signedAt,
  }) {
    return ContractEntity(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      title: title ?? this.title,
      content: content ?? this.content,
      value: value ?? this.value,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      signedAt: signedAt ?? this.signedAt,
    );
  }
}
