# Royal Rides - Student Transportation & Services App

A comprehensive Flutter mobile application and web admin dashboard for student transportation services, built by Zenoworks.

## 🎯 Project Overview

Royal Rides is a complete solution consisting of:
- **Mobile App (Flutter)**: Student-facing app for booking rides, Laisha services, and food delivery
- **Admin Dashboard (Flutter Web)**: Web-based management panel for admins
- **Firebase Backend**: Firestore, Authentication, Cloud Functions, and Cloud Messaging

## 📱 Features

### Mobile App Features

#### 🚗 Ride Booking
- Date and time selection from available slots
- Pickup/dropoff location selection (Upschool, Downschool, Town, Across, Custom)
- Seat selection (1-6 seats) with dynamic pricing
- Private ride option
- Round trip discount (10%)
- Real-time pricing calculation
- Digital receipt generation

#### 🛍️ Laisha Services (Errands & Packages)
- Buy Items service
- Send Package service  
- Receive Package service
- Location-based pickup/delivery
- Special instructions support
- Base pricing from K35

#### 🍔 Food Delivery
- Restaurant selection (popular + custom options)
- Order details input
- Flat K30 delivery fee
- Address specification
- Order amount tracking

#### 👤 User Management
- Google Sign-In integration
- Email/password authentication
- Guest mode support
- User profiles and history (authenticated users only)
- Service history tracking

#### 📱 Additional Features
- WhatsApp integration for driver contact
- Live location sharing
- Push notifications
- Offline support
- Modern, minimalistic UI

### Admin Dashboard Features

#### 📊 Dashboard Overview
- Service statistics (rides, Laisha, food delivery)
- Revenue tracking
- Real-time metrics
- Quick action buttons

#### 🚗 Service Management
- View all service requests
- Update request status
- Driver availability management
- Time slot configuration

#### 👨‍💼 Admin Features
- Secure admin authentication
- Request management interface
- Revenue analytics
- Customer data overview

## 🛠️ Tech Stack

- **Frontend**: Flutter (Mobile + Web)
- **Backend**: Firebase (Firestore, Auth, Functions, Messaging)
- **State Management**: Provider
- **Navigation**: GoRouter
- **UI**: Material Design 3, Google Fonts
- **External Integrations**: WhatsApp, Phone dialer

## 📋 Prerequisites

Before setting up the project, ensure you have:

- Flutter SDK (3.24.5 or later)
- Dart SDK (3.5.4 or later)
- Firebase CLI
- Android Studio / VS Code
- Git

## 🚀 Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd royal-rides
```

### 2. Firebase Setup

1. **Create Firebase Project**:
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project named "Royal Rides"
   - Enable Google Analytics (optional)

2. **Enable Firebase Services**:
   - **Authentication**: Enable Email/Password and Google Sign-In
   - **Firestore**: Create database in production mode
   - **Cloud Messaging**: Enable for push notifications
   - **Cloud Functions**: Enable for backend logic

3. **Configure Firebase for Flutter**:
   ```bash
   # Install Firebase CLI
   npm install -g firebase-tools
   
   # Login to Firebase
   firebase login
   
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli
   
   # Configure Firebase for both projects
   cd royal_rides_mobile
   flutterfire configure
   
   cd ../royal_rides_admin
   flutterfire configure
   ```

### 3. Mobile App Setup

```bash
cd royal_rides_mobile

# Install dependencies
flutter pub get

# Generate necessary files
flutter packages pub run build_runner build

# Run the app
flutter run
```

#### Android Configuration

1. **Update `android/app/build.gradle`**:
   ```gradle
   android {
       compileSdkVersion 34
       
       defaultConfig {
           minSdkVersion 21
           targetSdkVersion 34
       }
   }
   ```

2. **Add permissions in `android/app/src/main/AndroidManifest.xml`**:
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
   <uses-permission android:name="android.permission.CALL_PHONE" />
   ```

#### iOS Configuration

1. **Update `ios/Runner/Info.plist`**:
   ```xml
   <key>NSLocationWhenInUseUsageDescription</key>
   <string>This app needs location access for ride booking.</string>
   <key>LSApplicationQueriesSchemes</key>
   <array>
       <string>whatsapp</string>
       <string>tel</string>
   </array>
   ```

### 4. Admin Dashboard Setup

```bash
cd royal_rides_admin

# Install dependencies
flutter pub get

# Run for web
flutter run -d chrome
```

### 5. Firebase Security Rules

Update Firestore security rules in Firebase Console:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Rides collection
    match /rides/{rideId} {
      allow create: if true; // Allow guest and authenticated users
      allow read, update: if request.auth != null;
    }
    
    // Laisha collection
    match /laisha/{requestId} {
      allow create: if true;
      allow read, update: if request.auth != null;
    }
    
    // Food delivery collection
    match /food_delivery/{orderId} {
      allow create: if true;
      allow read, update: if request.auth != null;
    }
    
    // Receipts collection
    match /receipts/{receiptId} {
      allow read, write: if request.auth != null;
    }
    
    // Settings collection (admin only)
    match /settings/{document} {
      allow read: if true;
      allow write: if request.auth != null; // Add admin role check
    }
  }
}
```

### 6. Environment Configuration

Create environment configuration files:

**`royal_rides_mobile/lib/core/config/app_config.dart`**:
```dart
class AppConfig {
  static const String businessWhatsApp = '+260123456789'; // Update with real number
  static const String businessPhone = '+260123456789';    // Update with real number
  static const String businessEmail = 'support@royalrides.com';
  
  // Firebase configuration will be auto-generated
}
```

## 📱 App Usage

### For Students (Mobile App)

1. **First Launch**: Choose to sign in, create account, or continue as guest
2. **Home Screen**: Access three main services
3. **Booking Process**: 
   - Select service type
   - Fill required information
   - Review pricing
   - Submit request
4. **Contact Driver**: Use floating action buttons for WhatsApp/call
5. **History**: View past bookings (authenticated users only)

### For Admins (Web Dashboard)

1. **Login**: Use admin credentials (admin@royalrides.com / admin123)
2. **Dashboard**: View service statistics and revenue
3. **Manage Requests**: Update status, assign drivers
4. **Settings**: Configure time slots, driver availability

## 🔧 Customization

### Updating Business Information

1. **Contact Numbers**: Update in `AppConstants.businessWhatsApp` and `AppConstants.businessPhone`
2. **Pricing**: Modify pricing constants in `AppConstants`
3. **Locations**: Update `AppConstants.locationOptions` array
4. **Restaurants**: Modify `AppConstants.popularRestaurants` list

### UI Customization

1. **Colors**: Update `AppTheme.primaryColor` and `AppTheme.secondaryColor`
2. **Fonts**: Modify Google Fonts in `AppTheme`
3. **Spacing**: Adjust spacing constants in `AppTheme`

### Adding New Features

1. **New Service**: Create new feature folder, model, screen, and provider
2. **Admin Features**: Add new sections to admin dashboard
3. **Notifications**: Extend Firebase Cloud Messaging integration

## 📊 Database Structure

### Firestore Collections

```
users/
├── {userId}
    ├── email: string
    ├── displayName: string
    ├── phoneNumber: string
    ├── userType: string
    ├── createdAt: timestamp
    └── updatedAt: timestamp

rides/
├── {rideId}
    ├── userId: string (nullable)
    ├── customerName: string
    ├── customerPhone: string
    ├── requestedDate: timestamp
    ├── requestedTime: string
    ├── pickupLocation: string
    ├── dropoffLocation: string
    ├── numberOfSeats: number
    ├── isPrivateRide: boolean
    ├── isRoundTrip: boolean
    ├── totalPrice: number
    ├── status: string
    └── createdAt: timestamp

laisha/
├── {requestId}
    ├── userId: string (nullable)
    ├── customerName: string
    ├── serviceType: string
    ├── itemsList: array
    ├── pickupLocation: string
    ├── dropoffLocation: string
    ├── estimatedPrice: number
    └── status: string

food_delivery/
├── {orderId}
    ├── userId: string (nullable)
    ├── customerName: string
    ├── restaurant: string
    ├── orderDetails: string
    ├── orderAmount: number
    ├── deliveryFee: number
    ├── totalAmount: number
    ├── deliveryAddress: string
    └── status: string
```

## 🚀 Deployment

### Mobile App Deployment

#### Android (APK/AAB)
```bash
cd royal_rides_mobile

# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

#### iOS (IPA)
```bash
cd royal_rides_mobile

# Build for iOS
flutter build ios --release

# Archive in Xcode for App Store submission
```

### Web Dashboard Deployment

#### Firebase Hosting
```bash
cd royal_rides_admin

# Build for web
flutter build web --release

# Deploy to Firebase Hosting
firebase init hosting
firebase deploy
```

#### Alternative Hosting
- Deploy `build/web` folder to any web hosting service
- Ensure proper routing configuration for SPA

## 🔒 Security Considerations

1. **Firebase Security Rules**: Properly configured for user data protection
2. **Admin Authentication**: Implement proper admin role-based access
3. **API Keys**: Keep Firebase configuration secure
4. **User Data**: Comply with data protection regulations
5. **Input Validation**: Validate all user inputs on client and server side

## 🐛 Troubleshooting

### Common Issues

1. **Firebase Configuration**:
   - Ensure `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) are properly placed
   - Verify Firebase project configuration

2. **Dependencies**:
   - Run `flutter clean && flutter pub get` if facing dependency issues
   - Ensure Flutter SDK is up to date

3. **Platform-specific Issues**:
   - Check minimum SDK versions
   - Verify permissions in manifest files

4. **Build Issues**:
   - Clear build cache: `flutter clean`
   - Update dependencies: `flutter pub upgrade`

## 📞 Support

For technical support or questions:
- Email: support@zenoworks.com
- Documentation: This README file
- Issues: Create GitHub issues for bugs or feature requests

## 📄 License

This project is proprietary software developed by Zenoworks for Royal Rides.

## 🏗️ Project Structure

```
royal-rides/
├── royal_rides_mobile/          # Flutter mobile app
│   ├── lib/
│   │   ├── core/                # Core utilities, themes, services
│   │   ├── features/            # Feature-based modules
│   │   ├── shared/              # Shared components, models, providers
│   │   └── main.dart           # App entry point
│   ├── android/                 # Android-specific configuration
│   ├── ios/                     # iOS-specific configuration
│   └── pubspec.yaml            # Dependencies
├── royal_rides_admin/           # Flutter web admin dashboard
│   ├── lib/
│   │   ├── core/                # Core utilities, themes
│   │   ├── features/            # Admin features
│   │   ├── shared/              # Shared admin components
│   │   └── main.dart           # Admin app entry point
│   └── pubspec.yaml            # Admin dependencies
└── README.md                    # This file
```

## 🔄 Development Workflow

1. **Feature Development**: Create feature branch from main
2. **Testing**: Test on both mobile and web platforms
3. **Code Review**: Review code before merging
4. **Deployment**: Deploy to staging before production

---

**Built with ❤️ by Zenoworks for Royal Rides**