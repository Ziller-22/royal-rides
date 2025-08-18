import 'package:cloud_firestore/cloud_firestore.dart';

/// Ride Booking Model
/// Represents a ride booking request in the Royal Rides system
class RideModel {
  final String id;
  final String? userId; // null for guest users
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final DateTime requestedDate;
  final String requestedTime;
  final String pickupLocation;
  final String dropoffLocation;
  final int numberOfSeats;
  final bool isPrivateRide;
  final bool isRoundTrip;
  final double totalPrice;
  final double discount;
  final String status; // pending, confirmed, in_progress, completed, cancelled
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? driverNotes;
  final String? customerNotes;
  final String? receiptId;

  RideModel({
    required this.id,
    this.userId,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.requestedDate,
    required this.requestedTime,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.numberOfSeats,
    required this.isPrivateRide,
    required this.isRoundTrip,
    required this.totalPrice,
    required this.discount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.driverNotes,
    this.customerNotes,
    this.receiptId,
  });

  /// Create RideModel from Firebase document
  factory RideModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RideModel(
      id: doc.id,
      userId: data['userId'],
      customerName: data['customerName'] ?? '',
      customerPhone: data['customerPhone'] ?? '',
      customerEmail: data['customerEmail'],
      requestedDate: (data['requestedDate'] as Timestamp).toDate(),
      requestedTime: data['requestedTime'] ?? '',
      pickupLocation: data['pickupLocation'] ?? '',
      dropoffLocation: data['dropoffLocation'] ?? '',
      numberOfSeats: data['numberOfSeats'] ?? 1,
      isPrivateRide: data['isPrivateRide'] ?? false,
      isRoundTrip: data['isRoundTrip'] ?? false,
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
      discount: (data['discount'] ?? 0.0).toDouble(),
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      driverNotes: data['driverNotes'],
      customerNotes: data['customerNotes'],
      receiptId: data['receiptId'],
    );
  }

  /// Convert RideModel to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'requestedDate': Timestamp.fromDate(requestedDate),
      'requestedTime': requestedTime,
      'pickupLocation': pickupLocation,
      'dropoffLocation': dropoffLocation,
      'numberOfSeats': numberOfSeats,
      'isPrivateRide': isPrivateRide,
      'isRoundTrip': isRoundTrip,
      'totalPrice': totalPrice,
      'discount': discount,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'driverNotes': driverNotes,
      'customerNotes': customerNotes,
      'receiptId': receiptId,
    };
  }

  /// Create a copy of RideModel with updated fields
  RideModel copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    DateTime? requestedDate,
    String? requestedTime,
    String? pickupLocation,
    String? dropoffLocation,
    int? numberOfSeats,
    bool? isPrivateRide,
    bool? isRoundTrip,
    double? totalPrice,
    double? discount,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? driverNotes,
    String? customerNotes,
    String? receiptId,
  }) {
    return RideModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      requestedDate: requestedDate ?? this.requestedDate,
      requestedTime: requestedTime ?? this.requestedTime,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropoffLocation: dropoffLocation ?? this.dropoffLocation,
      numberOfSeats: numberOfSeats ?? this.numberOfSeats,
      isPrivateRide: isPrivateRide ?? this.isPrivateRide,
      isRoundTrip: isRoundTrip ?? this.isRoundTrip,
      totalPrice: totalPrice ?? this.totalPrice,
      discount: discount ?? this.discount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      driverNotes: driverNotes ?? this.driverNotes,
      customerNotes: customerNotes ?? this.customerNotes,
      receiptId: receiptId ?? this.receiptId,
    );
  }

  /// Get formatted date string
  String get formattedDate {
    return '${requestedDate.day}/${requestedDate.month}/${requestedDate.year}';
  }

  /// Get route description
  String get route => '$pickupLocation → $dropoffLocation';

  /// Check if ride is for guest user
  bool get isGuestRide => userId == null;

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

  /// Get original price before discount
  double get originalPrice => totalPrice + discount;

  @override
  String toString() {
    return 'RideModel(id: $id, customerName: $customerName, route: $route, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RideModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}