import 'print_order_status.dart';

/// Physical invitation print request to a registered invitation-printing vendor.
class PrintOrder {
  const PrintOrder({
    required this.id,
    required this.weddingId,
    required this.coupleId,
    required this.vendorId,
    required this.vendorName,
    required this.quantity,
    required this.status,
    this.templateId,
    this.templateTitle,
    this.notes,
    this.estimatedPriceEtb,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String weddingId;
  final String coupleId;
  final String vendorId;
  final String vendorName;
  final int quantity;
  final PrintOrderStatus status;
  final String? templateId;
  final String? templateTitle;
  final String? notes;
  final double? estimatedPriceEtb;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toMap() => {
        'weddingId': weddingId,
        'coupleId': coupleId,
        'vendorId': vendorId,
        'vendorName': vendorName,
        'quantity': quantity,
        'status': status.firestoreValue,
        'templateId': templateId,
        'templateTitle': templateTitle,
        'notes': notes,
        'estimatedPriceEtb': estimatedPriceEtb,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory PrintOrder.fromMap(String id, Map<String, dynamic> map) {
    return PrintOrder(
      id: id,
      weddingId: map['weddingId'] as String? ?? '',
      coupleId: map['coupleId'] as String? ?? '',
      vendorId: map['vendorId'] as String? ?? '',
      vendorName: map['vendorName'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      status: PrintOrderStatus.fromString(map['status'] as String?),
      templateId: map['templateId'] as String?,
      templateTitle: map['templateTitle'] as String?,
      notes: map['notes'] as String?,
      estimatedPriceEtb: (map['estimatedPriceEtb'] as num?)?.toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
    );
  }
}
