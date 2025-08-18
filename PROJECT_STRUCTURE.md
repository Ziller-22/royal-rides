# Royal Rides - Project Structure

Complete overview of the Royal Rides project architecture and file organization.

## 📁 Root Directory Structure

```
royal-rides/
├── royal_rides_mobile/          # Flutter mobile application
├── royal_rides_admin/           # Flutter web admin dashboard
├── README.md                    # Main project documentation
├── SETUP_GUIDE.md              # Quick setup instructions
├── FEATURES.md                  # Comprehensive feature documentation
└── PROJECT_STRUCTURE.md        # This file
```

## 📱 Mobile App Structure (`royal_rides_mobile/`)

```
royal_rides_mobile/
├── lib/
│   ├── main.dart                # App entry point
│   │
│   ├── core/                    # Core application utilities
│   │   ├── constants/
│   │   │   └── app_constants.dart       # App-wide constants
│   │   ├── theme/
│   │   │   └── app_theme.dart           # Material theme configuration
│   │   ├── services/
│   │   │   ├── firebase_service.dart    # Firebase initialization & services
│   │   │   └── auth_service.dart        # Authentication service
│   │   └── utils/
│   │       └── app_router.dart          # GoRouter navigation configuration
│   │
│   ├── shared/                  # Shared components across features
│   │   ├── models/              # Data models
│   │   │   ├── user_model.dart
│   │   │   ├── ride_model.dart
│   │   │   ├── laisha_model.dart
│   │   │   ├── food_delivery_model.dart
│   │   │   └── receipt_model.dart
│   │   ├── providers/           # State management providers
│   │   │   ├── auth_provider.dart       # Authentication state
│   │   │   └── app_provider.dart        # Global app state
│   │   └── widgets/             # Reusable UI components
│   │       ├── custom_text_field.dart
│   │       └── loading_button.dart
│   │
│   └── features/                # Feature-based modules
│       ├── auth/                # Authentication feature
│       │   └── screens/
│       │       ├── splash_screen.dart
│       │       ├── welcome_screen.dart
│       │       ├── login_screen.dart
│       │       └── register_screen.dart
│       │
│       ├── home/                # Home dashboard
│       │   └── screens/
│       │       └── home_screen.dart
│       │
│       ├── ride_booking/        # Ride booking feature
│       │   ├── screens/
│       │   │   └── ride_booking_screen.dart
│       │   └── services/
│       │       └── pricing_service.dart
│       │
│       ├── laisha/              # Laisha services feature
│       │   └── screens/
│       │       └── laisha_screen.dart
│       │
│       ├── food_delivery/       # Food delivery feature
│       │   └── screens/
│       │       └── food_delivery_screen.dart
│       │
│       ├── history/             # Service history
│       │   └── screens/
│       │       └── history_screen.dart
│       │
│       └── profile/             # User profile
│           └── screens/
│               └── profile_screen.dart
│
├── android/                     # Android-specific configuration
│   ├── app/
│   │   ├── build.gradle         # Android build configuration
│   │   └── src/main/
│   │       ├── AndroidManifest.xml      # Android permissions & config
│   │       └── kotlin/...               # Android native code
│   └── gradle/...               # Gradle wrapper files
│
├── ios/                         # iOS-specific configuration
│   ├── Runner/
│   │   ├── Info.plist          # iOS app configuration
│   │   └── ...                 # iOS native files
│   └── Runner.xcodeproj/       # Xcode project files
│
├── assets/                      # App assets
│   ├── images/                 # Image assets
│   └── icons/                  # Icon assets
│
└── pubspec.yaml                # Flutter dependencies & configuration
```

## 🖥️ Admin Dashboard Structure (`royal_rides_admin/`)

```
royal_rides_admin/
├── lib/
│   ├── main.dart                # Admin app entry point
│   │
│   ├── core/                    # Core admin utilities
│   │   ├── theme/
│   │   │   └── admin_theme.dart         # Admin theme configuration
│   │   ├── services/
│   │   │   └── firebase_service.dart    # Firebase service for admin
│   │   ├── utils/
│   │   │   └── app_router.dart          # Admin app routing
│   │   └── constants/
│   │       └── admin_constants.dart     # Admin-specific constants
│   │
│   ├── shared/                  # Shared admin components
│   │   ├── providers/           # Admin state management
│   │   │   ├── auth_provider.dart       # Admin authentication
│   │   │   └── dashboard_provider.dart  # Dashboard data management
│   │   ├── models/              # Admin data models
│   │   │   └── admin_models.dart        # Admin-specific models
│   │   └── widgets/             # Reusable admin widgets
│   │       └── admin_widgets.dart       # Common admin UI components
│   │
│   └── features/                # Admin feature modules
│       ├── auth/                # Admin authentication
│       │   └── login_screen.dart
│       │
│       ├── dashboard/           # Main dashboard
│       │   └── dashboard_screen.dart
│       │
│       ├── rides/               # Ride management
│       │   └── rides_management_screen.dart
│       │
│       ├── laisha/              # Laisha management
│       │   └── laisha_management_screen.dart
│       │
│       ├── food_delivery/       # Food delivery management
│       │   └── food_delivery_management_screen.dart
│       │
│       └── analytics/           # Analytics & reporting
│           └── analytics_screen.dart
│
├── web/                         # Web-specific configuration
│   ├── index.html              # Web app HTML template
│   ├── manifest.json           # Web app manifest
│   └── icons/                  # Web app icons
│
├── assets/                      # Admin assets
│   ├── images/                 # Admin images
│   └── icons/                  # Admin icons
│
└── pubspec.yaml                # Admin Flutter dependencies
```

## 🏗️ Architecture Overview

### Mobile App Architecture

#### Presentation Layer
- **Screens**: UI screens for each feature
- **Widgets**: Reusable UI components
- **Providers**: State management using Provider pattern

#### Business Logic Layer
- **Services**: Business logic and external integrations
- **Models**: Data structures and business entities
- **Providers**: Application state management

#### Data Layer
- **Firebase**: Cloud Firestore for data persistence
- **Local Storage**: SharedPreferences for app settings
- **Caching**: Local data caching for offline support

### Admin Dashboard Architecture

#### Web Interface Layer
- **Dashboard Screens**: Admin management interfaces
- **Charts & Analytics**: Data visualization components
- **Forms**: Data input and management forms

#### Admin Logic Layer
- **Management Services**: Admin operations and business logic
- **Data Aggregation**: Statistics and reporting logic
- **User Management**: Admin authentication and permissions

#### Data Management Layer
- **Firebase Admin**: Server-side Firebase operations
- **Real-time Updates**: Live data synchronization
- **Export/Import**: Data backup and migration

## 🔄 Data Flow Architecture

### Mobile App Data Flow

```
User Interaction
    ↓
UI Screen (Widget)
    ↓
Provider (State Management)
    ↓
Service Layer (Business Logic)
    ↓
Firebase/Local Storage
    ↓
Model Classes
    ↓
Provider Updates
    ↓
UI Updates
```

### Admin Dashboard Data Flow

```
Admin Action
    ↓
Dashboard Screen
    ↓
Dashboard Provider
    ↓
Firebase Service
    ↓
Firestore Database
    ↓
Real-time Updates
    ↓
Mobile App Notifications
```

## 🔥 Firebase Structure

### Firestore Collections

```
firestore/
├── users/                       # User accounts
│   └── {userId}/
│       ├── email: string
│       ├── displayName: string
│       ├── phoneNumber: string
│       ├── userType: string
│       ├── createdAt: timestamp
│       └── updatedAt: timestamp
│
├── rides/                       # Ride bookings
│   └── {rideId}/
│       ├── userId: string?
│       ├── customerName: string
│       ├── customerPhone: string
│       ├── requestedDate: timestamp
│       ├── pickupLocation: string
│       ├── dropoffLocation: string
│       ├── numberOfSeats: number
│       ├── totalPrice: number
│       ├── status: string
│       └── createdAt: timestamp
│
├── laisha/                      # Laisha services
│   └── {requestId}/
│       ├── userId: string?
│       ├── customerName: string
│       ├── serviceType: string
│       ├── itemsList: array
│       ├── pickupLocation: string
│       ├── dropoffLocation: string
│       ├── estimatedPrice: number
│       └── status: string
│
├── food_delivery/               # Food delivery orders
│   └── {orderId}/
│       ├── userId: string?
│       ├── customerName: string
│       ├── restaurant: string
│       ├── orderDetails: string
│       ├── deliveryAddress: string
│       ├── totalAmount: number
│       └── status: string
│
├── receipts/                    # Service receipts
│   └── {receiptId}/
│       ├── serviceType: string
│       ├── serviceId: string
│       ├── customerName: string
│       ├── total: number
│       ├── receiptNumber: string
│       └── createdAt: timestamp
│
└── settings/                    # App configuration
    ├── driver_status/
    │   ├── status: string
    │   └── updatedAt: timestamp
    └── time_slots/
        └── available_slots: array
```

### Firebase Authentication

```
Firebase Auth/
├── Email/Password Providers
├── Google Sign-In Provider
├── User Management
├── Custom Claims (Admin Roles)
└── Security Rules
```

### Firebase Cloud Functions

```
functions/
├── receiptGeneration/           # Automatic receipt creation
├── notificationTriggers/        # Push notification automation
├── dataValidation/              # Server-side validation
└── analyticsProcessing/         # Data aggregation for analytics
```

## 📦 Dependencies Overview

### Mobile App Dependencies (`pubspec.yaml`)

#### Core Flutter
- `flutter`: Flutter SDK
- `cupertino_icons`: iOS-style icons

#### Firebase
- `firebase_core`: Firebase initialization
- `firebase_auth`: Authentication
- `cloud_firestore`: Database
- `firebase_messaging`: Push notifications
- `firebase_storage`: File storage
- `google_sign_in`: Google authentication

#### State Management
- `provider`: State management solution

#### Navigation
- `go_router`: Declarative routing

#### UI & Design
- `google_fonts`: Custom fonts
- `flutter_svg`: SVG support

#### Utilities
- `intl`: Internationalization
- `uuid`: Unique ID generation
- `shared_preferences`: Local storage
- `url_launcher`: External URL handling
- `permission_handler`: Device permissions
- `geolocator`: Location services

#### PDF & Receipts
- `pdf`: PDF generation
- `printing`: Print functionality
- `path_provider`: File system access

### Admin Dashboard Dependencies

#### Core Flutter Web
- `flutter`: Flutter SDK for web
- `cupertino_icons`: Icons

#### Firebase
- `firebase_core`: Firebase initialization
- `firebase_auth`: Admin authentication
- `cloud_firestore`: Database access
- `firebase_messaging`: Notifications

#### State Management & Navigation
- `provider`: State management
- `go_router`: Web routing

#### UI Components
- `google_fonts`: Typography
- `fl_chart`: Charts and graphs
- `data_table_2`: Advanced data tables

#### Data Export
- `csv`: CSV file generation

## 🚀 Build & Deployment Structure

### Mobile App Builds

```
build/
├── app/
│   ├── outputs/
│   │   ├── flutter-apk/         # Android APK files
│   │   └── bundle/              # Android App Bundle
│   └── intermediates/           # Build intermediates
└── ios/
    └── iphoneos/               # iOS build artifacts
```

### Web Dashboard Builds

```
build/
└── web/                        # Web build output
    ├── index.html             # Main HTML file
    ├── main.dart.js           # Compiled Dart code
    ├── assets/                # Web assets
    └── icons/                 # Web app icons
```

## 🔧 Configuration Files

### Flutter Configuration
- `pubspec.yaml`: Dependencies and assets
- `analysis_options.yaml`: Code analysis rules
- `flutter_launcher_icons.yaml`: App icon configuration

### Platform Configuration
- `android/app/build.gradle`: Android build settings
- `ios/Runner/Info.plist`: iOS app configuration
- `web/index.html`: Web app HTML template

### Firebase Configuration
- `firebase_options.dart`: Auto-generated Firebase config
- `firestore.rules`: Database security rules
- `firebase.json`: Firebase project configuration

This structure provides a scalable, maintainable architecture for both the mobile app and admin dashboard, with clear separation of concerns and modular organization.