import '../../../core/constants/app_constants.dart';

/// Pricing Service
/// Handles all pricing calculations for Royal Rides services
class PricingService {
  /// Calculate ride price based on parameters
  static RidePricing calculateRidePrice({
    required int numberOfSeats,
    required bool isPrivateRide,
    required bool isRoundTrip,
  }) {
    double basePrice = 0.0;
    double discount = 0.0;

    if (isPrivateRide) {
      // Private ride has fixed base price
      basePrice = AppConstants.privateTripBasePrice;
    } else {
      // Calculate based on number of seats
      basePrice = AppConstants.basePricePerSeat * numberOfSeats;

      // Apply seat-based discounts
      if (numberOfSeats == 2) {
        discount = basePrice * (AppConstants.twoSeatsDiscountPercentage / 100);
      } else if (numberOfSeats >= 3) {
        discount = basePrice * (AppConstants.threePlusSeatsDiscountPercentage / 100);
      }
    }

    double subtotal = basePrice - discount;

    // Apply round trip discount
    double roundTripDiscount = 0.0;
    if (isRoundTrip) {
      roundTripDiscount = subtotal * (AppConstants.roundTripDiscountPercentage / 100);
    }

    double totalPrice = subtotal - roundTripDiscount;
    double totalDiscount = discount + roundTripDiscount;

    return RidePricing(
      originalPrice: basePrice,
      discount: totalDiscount,
      totalPrice: totalPrice,
      breakdown: _generateBreakdown(
        numberOfSeats: numberOfSeats,
        isPrivateRide: isPrivateRide,
        isRoundTrip: isRoundTrip,
        basePrice: basePrice,
        discount: discount,
        roundTripDiscount: roundTripDiscount,
      ),
    );
  }

  /// Calculate Laisha service price
  static LaishaPricing calculateLaishaPrice({
    required String serviceType,
    double? estimatedAmount,
  }) {
    double basePrice = AppConstants.laishaBasePrice;
    double totalPrice = basePrice;

    // For buy items service, add estimated amount if provided
    if (serviceType == AppConstants.laishaBuyItems && estimatedAmount != null) {
      totalPrice += estimatedAmount;
    }

    return LaishaPricing(
      basePrice: basePrice,
      estimatedAmount: estimatedAmount ?? 0.0,
      totalPrice: totalPrice,
    );
  }

  /// Calculate food delivery price
  static FoodDeliveryPricing calculateFoodDeliveryPrice({
    double? orderAmount,
  }) {
    double deliveryFee = AppConstants.foodDeliveryFee;
    double totalPrice = deliveryFee + (orderAmount ?? 0.0);

    return FoodDeliveryPricing(
      deliveryFee: deliveryFee,
      orderAmount: orderAmount ?? 0.0,
      totalPrice: totalPrice,
    );
  }

  /// Generate pricing breakdown for rides
  static List<PricingBreakdownItem> _generateBreakdown({
    required int numberOfSeats,
    required bool isPrivateRide,
    required bool isRoundTrip,
    required double basePrice,
    required double discount,
    required double roundTripDiscount,
  }) {
    List<PricingBreakdownItem> breakdown = [];

    if (isPrivateRide) {
      breakdown.add(PricingBreakdownItem(
        description: 'Private Ride',
        amount: basePrice,
      ));
    } else {
      breakdown.add(PricingBreakdownItem(
        description: '$numberOfSeats seat${numberOfSeats > 1 ? 's' : ''} × K${AppConstants.basePricePerSeat}',
        amount: basePrice,
      ));

      if (discount > 0) {
        String discountText = numberOfSeats == 2 
          ? '2.5% discount per seat'
          : '5% discount per seat';
        breakdown.add(PricingBreakdownItem(
          description: discountText,
          amount: -discount,
          isDiscount: true,
        ));
      }
    }

    if (roundTripDiscount > 0) {
      breakdown.add(PricingBreakdownItem(
        description: 'Round trip discount (10%)',
        amount: -roundTripDiscount,
        isDiscount: true,
      ));
    }

    return breakdown;
  }
}

/// Ride Pricing Result
class RidePricing {
  final double originalPrice;
  final double discount;
  final double totalPrice;
  final List<PricingBreakdownItem> breakdown;

  RidePricing({
    required this.originalPrice,
    required this.discount,
    required this.totalPrice,
    required this.breakdown,
  });
}

/// Laisha Pricing Result
class LaishaPricing {
  final double basePrice;
  final double estimatedAmount;
  final double totalPrice;

  LaishaPricing({
    required this.basePrice,
    required this.estimatedAmount,
    required this.totalPrice,
  });
}

/// Food Delivery Pricing Result
class FoodDeliveryPricing {
  final double deliveryFee;
  final double orderAmount;
  final double totalPrice;

  FoodDeliveryPricing({
    required this.deliveryFee,
    required this.orderAmount,
    required this.totalPrice,
  });
}

/// Pricing Breakdown Item
class PricingBreakdownItem {
  final String description;
  final double amount;
  final bool isDiscount;

  PricingBreakdownItem({
    required this.description,
    required this.amount,
    this.isDiscount = false,
  });
}