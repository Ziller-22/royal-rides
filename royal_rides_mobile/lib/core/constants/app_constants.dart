/// Application Constants
/// Contains all the constant values used throughout the Royal Rides app
class AppConstants {
  // App Information
  static const String appName = 'Royal Rides';
  static const String companyName = 'Zenoworks';
  static const String appVersion = '1.0.0';

  // Business Contact Information
  static const String businessWhatsApp = '+260123456789'; // Replace with actual number
  static const String businessPhone = '+260123456789'; // Replace with actual number
  static const String businessEmail = 'support@royalrides.com';

  // Service Types
  static const String serviceRideBooking = 'ride_booking';
  static const String serviceLaisha = 'laisha';
  static const String serviceFoodDelivery = 'food_delivery';

  // Laisha Service Types
  static const String laishaBuyItems = 'buy_items';
  static const String laishaSendPackage = 'send_package';
  static const String laishaReceivePackage = 'receive_package';

  // Pricing Constants
  static const double basePricePerSeat = 50.0; // K50 per seat
  static const double twoSeatsDiscountPercentage = 2.5; // 2.5% discount per seat
  static const double threePlusSeatsDiscountPercentage = 5.0; // 5% discount per seat
  static const double roundTripDiscountPercentage = 10.0; // 10% discount for round trip
  static const double privateTripBasePrice = 150.0; // K150 for private trip
  static const double laishaBasePrice = 35.0; // K35 base price for Laisha services
  static const double foodDeliveryFee = 30.0; // K30 flat delivery fee

  // Location Options
  static const List<String> locationOptions = [
    'Upschool',
    'Downschool',
    'Town',
    'Across',
    'Custom Location',
  ];

  // Popular Restaurants (can be expanded)
  static const List<String> popularRestaurants = [
    'KFC',
    'Pizza Hut',
    'Nandos',
    'Steers',
    'Hungry Lion',
    'Local Restaurant',
    'Other',
  ];

  // Time Slots (will be managed from admin dashboard)
  static const List<String> defaultTimeSlots = [
    '07:00 AM',
    '08:00 AM',
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '01:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
    '05:00 PM',
    '06:00 PM',
    '07:00 PM',
    '08:00 PM',
  ];

  // Driver Status
  static const String driverOnCampus = 'on_campus';
  static const String driverInTown = 'in_town';
  static const String driverAcross = 'across';
  static const String driverUnavailable = 'unavailable';

  // Request Status
  static const String statusPending = 'pending';
  static const String statusConfirmed = 'confirmed';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String ridesCollection = 'rides';
  static const String laishaCollection = 'laisha';
  static const String foodDeliveryCollection = 'food_delivery';
  static const String receiptsCollection = 'receipts';
  static const String settingsCollection = 'settings';
  static const String timeSlotsCollection = 'time_slots';

  // Shared Preferences Keys
  static const String keyIsFirstLaunch = 'is_first_launch';
  static const String keyUserType = 'user_type';
  static const String keyGuestMode = 'guest_mode';
  static const String keyLastLocation = 'last_location';

  // User Types
  static const String userTypeGuest = 'guest';
  static const String userTypeRegistered = 'registered';
  static const String userTypeAdmin = 'admin';

  // Validation Constants
  static const int minPhoneNumberLength = 10;
  static const int maxPhoneNumberLength = 15;
  static const int maxSeats = 6;
  static const int minSeats = 1;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardElevation = 2.0;
  static const double buttonHeight = 48.0;
  static const double iconSize = 24.0;
  static const double avatarRadius = 20.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Error Messages
  static const String errorGeneral = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'No internet connection. Please check your connection.';
  static const String errorAuth = 'Authentication failed. Please try again.';
  static const String errorPermission = 'Permission denied. Please grant required permissions.';

  // Success Messages
  static const String successRequestSubmitted = 'Request submitted successfully!';
  static const String successReceiptGenerated = 'Receipt generated successfully!';
  static const String successAccountCreated = 'Account created successfully!';

  // WhatsApp Messages Templates
  static String getWhatsAppMessage({
    required String serviceType,
    required String customerName,
    required String details,
  }) {
    return '''
Hello! I'm requesting a $serviceType service through Royal Rides.

Customer: $customerName
Service: $serviceType
Details: $details

Please confirm availability and pricing. Thank you!
''';
  }

  static String getLocationShareMessage({
    required String customerName,
    required String serviceType,
  }) {
    return '''
Hi! This is $customerName from Royal Rides.
I'm sharing my live location for the $serviceType service.
''';
  }
}