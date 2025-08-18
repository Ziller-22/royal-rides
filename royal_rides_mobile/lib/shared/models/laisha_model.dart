import 'package:cloud_firestore/cloud_firestore.dart';

/// Laisha Service Model
/// Represents a Laisha (errands/packages) service request
class LaishaModel {
  final String id;
  final String? userId; // null for guest users
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String serviceType; // 'buy_items', 'send_package', 'receive_package'
  final List<String> itemsList;
  final String pickupLocation;
  final String dropoffLocation;
  final String specialInstructions;
  final double? estimatedPrice;
  final double? finalPrice;
  final String status; // pending, confirmed, in_progress, completed, cancelled
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? driverNotes;
  final String? receiptId;

  LaishaModel({
    required this.id,
    this.userId,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.serviceType,
    required this.itemsList,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.specialInstructions,
    this.estimatedPrice,
    this.finalPrice,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.driverNotes,
    this.receiptId,
  });

  /// Create LaishaModel from Firebase document
  factory LaishaModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LaishaModel(
      id: doc.id,
      userId: data['userId'],
      customerName: data['customerName'] ?? '',
      customerPhone: data['customerPhone'] ?? '',
      customerEmail: data['customerEmail'],
      serviceType: data['serviceType'] ?? 'buy_items',
      itemsList: List<String>.from(data['itemsList'] ?? []),
      pickupLocation: data['pickupLocation'] ?? '',
      dropoffLocation: data['dropoffLocation'] ?? '',
      specialInstructions: data['specialInstructions'] ?? '',
      estimatedPrice: data['estimatedPrice']?.toDouble(),
      finalPrice: data['finalPrice']?.toDouble(),
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      driverNotes: data['driverNotes'],
      receiptId: data['receiptId'],
    );
  }

  /// Convert LaishaModel to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'serviceType': serviceType,
      'itemsList': itemsList,
      'pickupLocation': pickupLocation,
      'dropoffLocation': dropoffLocation,
      'specialInstructions': specialInstructions,
      'estimatedPrice': estimatedPrice,
      'finalPrice': finalPrice,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'driverNotes': driverNotes,
      'receiptId': receiptId,
    };
  }

  /// Create a copy of LaishaModel with updated fields
  LaishaModel copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? serviceType,
    List<String>? itemsList,
    String? pickupLocation,
    String? dropoffLocation,
    String? specialInstructions,
    double? estimatedPrice,
    double? finalPrice,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? driverNotes,
    String? receiptId,
  }) {
    return LaishaModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      serviceType: serviceType ?? this.serviceType,
      itemsList: itemsList ?? this.itemsList,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropoffLocation: dropoffLocation ?? this.dropoffLocation,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      driverNotes: driverNotes ?? this.driverNotes,
      receiptId: receiptId ?? this.receiptId,
    );
  }

  /// Get service type display name
  String get serviceTypeDisplayName {
    switch (serviceType) {
      case 'buy_items':
        return 'Buy Items';
      case 'send_package':
        return 'Send Package';
      case 'receive_package':
        return 'Receive Package';
      default:
        return 'Unknown Service';
    }
  }

  /// Get items as formatted string
  String get itemsDisplayString {
    if (itemsList.isEmpty) return 'No items specified';
    return itemsList.join(', ');
  }

  /// Get route description
  String get route => '$pickupLocation → $dropoffLocation';

  /// Check if service is for guest user
  bool get isGuestService => userId == null;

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

  /// Get price to display (final price if available, otherwise estimated)
  double? get displayPrice => finalPrice ?? estimatedPrice;

  /// Get formatted date string
  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  @override
  String toString() {
    return 'LaishaModel(id: $id, customerName: $customerName, serviceType: $serviceType, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LaishaModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}