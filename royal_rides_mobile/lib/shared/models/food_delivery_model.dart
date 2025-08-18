import 'package:cloud_firestore/cloud_firestore.dart';

/// Food Delivery Model
/// Represents a food delivery request in the Royal Rides system
class FoodDeliveryModel {
  final String id;
  final String? userId; // null for guest users
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String restaurant;
  final String orderDetails;
  final double? orderAmount;
  final double deliveryFee;
  final double totalAmount;
  final String deliveryAddress;
  final String status; // pending, confirmed, in_progress, completed, cancelled
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? driverNotes;
  final String? customerNotes;
  final String? receiptId;

  FoodDeliveryModel({
    required this.id,
    this.userId,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.restaurant,
    required this.orderDetails,
    this.orderAmount,
    required this.deliveryFee,
    required this.totalAmount,
    required this.deliveryAddress,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.driverNotes,
    this.customerNotes,
    this.receiptId,
  });

  /// Create FoodDeliveryModel from Firebase document
  factory FoodDeliveryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FoodDeliveryModel(
      id: doc.id,
      userId: data['userId'],
      customerName: data['customerName'] ?? '',
      customerPhone: data['customerPhone'] ?? '',
      customerEmail: data['customerEmail'],
      restaurant: data['restaurant'] ?? '',
      orderDetails: data['orderDetails'] ?? '',
      orderAmount: data['orderAmount']?.toDouble(),
      deliveryFee: (data['deliveryFee'] ?? 30.0).toDouble(),
      totalAmount: (data['totalAmount'] ?? 30.0).toDouble(),
      deliveryAddress: data['deliveryAddress'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      driverNotes: data['driverNotes'],
      customerNotes: data['customerNotes'],
      receiptId: data['receiptId'],
    );
  }

  /// Convert FoodDeliveryModel to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'restaurant': restaurant,
      'orderDetails': orderDetails,
      'orderAmount': orderAmount,
      'deliveryFee': deliveryFee,
      'totalAmount': totalAmount,
      'deliveryAddress': deliveryAddress,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'driverNotes': driverNotes,
      'customerNotes': customerNotes,
      'receiptId': receiptId,
    };
  }

  /// Create a copy of FoodDeliveryModel with updated fields
  FoodDeliveryModel copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? restaurant,
    String? orderDetails,
    double? orderAmount,
    double? deliveryFee,
    double? totalAmount,
    String? deliveryAddress,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? driverNotes,
    String? customerNotes,
    String? receiptId,
  }) {
    return FoodDeliveryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      restaurant: restaurant ?? this.restaurant,
      orderDetails: orderDetails ?? this.orderDetails,
      orderAmount: orderAmount ?? this.orderAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      totalAmount: totalAmount ?? this.totalAmount,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      driverNotes: driverNotes ?? this.driverNotes,
      customerNotes: customerNotes ?? this.customerNotes,
      receiptId: receiptId ?? this.receiptId,
    );
  }

  /// Check if delivery is for guest user
  bool get isGuestDelivery => userId == null;

  /// Get status color based on current status
  String get statusColor {
    switch (status) {
      case 'pending':
        return 'orange';
      case 'confirmed':
        return 'blue';
      case 'in_progress':
        return 'purple';
      case 'completed':
        return 'green';
      case 'cancelled':
        return 'red';
      default:
        return 'gray';
    }
  }

  /// Get formatted date string
  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  /// Get order summary
  String get orderSummary {
    if (orderDetails.length > 50) {
      return '${orderDetails.substring(0, 50)}...';
    }
    return orderDetails;
  }

  /// Get restaurant display name
  String get restaurantDisplayName {
    if (restaurant.toLowerCase() == 'other' || restaurant.toLowerCase() == 'local restaurant') {
      return 'Custom Restaurant';
    }
    return restaurant;
  }

  @override
  String toString() {
    return 'FoodDeliveryModel(id: $id, customerName: $customerName, restaurant: $restaurant, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FoodDeliveryModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}