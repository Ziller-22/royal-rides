import 'package:cloud_firestore/cloud_firestore.dart';

/// Receipt Model
/// Represents a receipt for any service in the Royal Rides system
class ReceiptModel {
  final String id;
  final String serviceType; // 'ride_booking', 'laisha', 'food_delivery'
  final String serviceId; // ID of the related service
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final DateTime serviceDate;
  final Map<String, dynamic> serviceDetails;
  final List<ReceiptLineItem> lineItems;
  final double subtotal;
  final double discount;
  final double total;
  final DateTime createdAt;
  final String receiptNumber;

  ReceiptModel({
    required this.id,
    required this.serviceType,
    required this.serviceId,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.serviceDate,
    required this.serviceDetails,
    required this.lineItems,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.createdAt,
    required this.receiptNumber,
  });

  /// Create ReceiptModel from Firebase document
  factory ReceiptModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReceiptModel(
      id: doc.id,
      serviceType: data['serviceType'] ?? '',
      serviceId: data['serviceId'] ?? '',
      customerName: data['customerName'] ?? '',
      customerPhone: data['customerPhone'] ?? '',
      customerEmail: data['customerEmail'],
      serviceDate: (data['serviceDate'] as Timestamp).toDate(),
      serviceDetails: Map<String, dynamic>.from(data['serviceDetails'] ?? {}),
      lineItems: (data['lineItems'] as List<dynamic>?)
              ?.map((item) => ReceiptLineItem.fromMap(item))
              .toList() ??
          [],
      subtotal: (data['subtotal'] ?? 0.0).toDouble(),
      discount: (data['discount'] ?? 0.0).toDouble(),
      total: (data['total'] ?? 0.0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      receiptNumber: data['receiptNumber'] ?? '',
    );
  }

  /// Convert ReceiptModel to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'serviceType': serviceType,
      'serviceId': serviceId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'serviceDate': Timestamp.fromDate(serviceDate),
      'serviceDetails': serviceDetails,
      'lineItems': lineItems.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'total': total,
      'createdAt': Timestamp.fromDate(createdAt),
      'receiptNumber': receiptNumber,
    };
  }

  /// Get service type display name
  String get serviceTypeDisplayName {
    switch (serviceType) {
      case 'ride_booking':
        return 'Ride Booking';
      case 'laisha':
        return 'Laisha Service';
      case 'food_delivery':
        return 'Food Delivery';
      default:
        return 'Service';
    }
  }

  /// Get formatted date string
  String get formattedDate {
    return '${serviceDate.day}/${serviceDate.month}/${serviceDate.year}';
  }

  /// Get formatted receipt number
  String get formattedReceiptNumber {
    return 'RR-${receiptNumber.padLeft(6, '0')}';
  }

  @override
  String toString() {
    return 'ReceiptModel(id: $id, receiptNumber: $receiptNumber, serviceType: $serviceType, total: $total)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReceiptModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Receipt Line Item
/// Represents a single line item in a receipt
class ReceiptLineItem {
  final String description;
  final int quantity;
  final double unitPrice;
  final double total;

  ReceiptLineItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.total,
  });

  /// Create ReceiptLineItem from Map
  factory ReceiptLineItem.fromMap(Map<String, dynamic> map) {
    return ReceiptLineItem(
      description: map['description'] ?? '',
      quantity: map['quantity'] ?? 1,
      unitPrice: (map['unitPrice'] ?? 0.0).toDouble(),
      total: (map['total'] ?? 0.0).toDouble(),
    );
  }

  /// Convert ReceiptLineItem to Map
  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'total': total,
    };
  }

  @override
  String toString() {
    return 'ReceiptLineItem(description: $description, quantity: $quantity, total: $total)';
  }
}