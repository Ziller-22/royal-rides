# Royal Rides - Quick Setup Guide

This guide will help you get Royal Rides up and running quickly.

## 🚀 Quick Start (5 minutes)

### 1. Prerequisites Check
```bash
# Check Flutter installation
flutter --version

# Check Firebase CLI
firebase --version

# If not installed, install Flutter from: https://flutter.dev/docs/get-started/install
# Install Firebase CLI: npm install -g firebase-tools
```

### 2. Project Setup
```bash
# Clone and setup
git clone <repository-url>
cd royal-rides

# Setup mobile app
cd royal_rides_mobile
flutter pub get

# Setup admin dashboard
cd ../royal_rides_admin
flutter pub get
```

### 3. Firebase Quick Setup

1. **Create Firebase Project**:
   - Go to https://console.firebase.google.com/
   - Click "Add project" → Enter "Royal Rides" → Continue
   - Enable Google Analytics (optional) → Create project

2. **Enable Services**:
   - **Authentication**: Go to Authentication → Sign-in method → Enable "Email/Password" and "Google"
   - **Firestore**: Go to Firestore Database → Create database → Start in production mode
   - **Cloud Messaging**: Go to Cloud Messaging → Enable

3. **Configure Apps**:
   ```bash
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli
   
   # Login to Firebase
   firebase login
   
   # Configure mobile app
   cd royal_rides_mobile
   flutterfire configure --project=royal-rides
   
   # Configure admin dashboard
   cd ../royal_rides_admin
   flutterfire configure --project=royal-rides
   ```

### 4. Update Configuration

Edit `royal_rides_mobile/lib/core/constants/app_constants.dart`:
```dart
// Update these with your actual business numbers
static const String businessWhatsApp = '+260XXXXXXXXX'; // Your WhatsApp number
static const String businessPhone = '+260XXXXXXXXX';    // Your phone number
static const String businessEmail = 'your-email@domain.com';
```

### 5. Run the Apps

**Mobile App**:
```bash
cd royal_rides_mobile
flutter run
```

**Admin Dashboard**:
```bash
cd royal_rides_admin
flutter run -d chrome
```

## 📱 Testing the Apps

### Mobile App Testing

1. **Launch App** → Should show splash screen → Welcome screen
2. **Continue as Guest** → Home screen with 3 service options
3. **Test Ride Booking**:
   - Tap "Ride Booking"
   - Fill form with test data
   - Select date/time, locations, seats
   - Check pricing calculation
   - Submit booking

4. **Test WhatsApp Integration**:
   - Tap "WhatsApp Driver" button
   - Should open WhatsApp with business number

### Admin Dashboard Testing

1. **Open Admin Dashboard** → Should show login screen
2. **Login** with default credentials:
   - Email: `admin@royalrides.com`
   - Password: `admin123`
3. **Dashboard** → Should show statistics and quick actions

## 🔧 Common Setup Issues & Solutions

### Issue: "Firebase project not found"
**Solution**: Ensure you've created the Firebase project and configured it correctly
```bash
firebase projects:list  # Check your projects
flutterfire configure   # Reconfigure if needed
```

### Issue: "Google Services file missing"
**Solution**: The `flutterfire configure` command should generate these files automatically. If missing:
- Android: `android/app/google-services.json`
- iOS: `ios/Runner/GoogleService-Info.plist`

### Issue: "Dependencies not found"
**Solution**:
```bash
flutter clean
flutter pub get
```

### Issue: "Build fails on Android"
**Solution**: Update `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

### Issue: "WhatsApp not opening"
**Solution**: Ensure WhatsApp is installed on device and the phone number format is correct (+260XXXXXXXXX)

## 📊 Firebase Console Setup

### 1. Firestore Database Rules
Go to Firestore → Rules and paste:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true; // Temporary - update for production
    }
  }
}
```

### 2. Authentication Setup
- Go to Authentication → Sign-in method
- Enable Email/Password
- Enable Google (add your app's SHA-1 fingerprint for Android)

### 3. Cloud Messaging
- Go to Cloud Messaging
- Note the Server Key for future use

## 🎨 Customization Quick Guide

### Change App Colors
Edit `royal_rides_mobile/lib/core/theme/app_theme.dart`:
```dart
static const Color primaryColor = Color(0xFF1565C0); // Change this
static const Color secondaryColor = Color(0xFFFFD700); // Change this
```

### Update Business Info
Edit `royal_rides_mobile/lib/core/constants/app_constants.dart`:
```dart
static const String appName = 'Your App Name';
static const String companyName = 'Your Company';
static const String businessWhatsApp = '+260XXXXXXXXX';
```

### Modify Pricing
Edit pricing constants in `app_constants.dart`:
```dart
static const double basePricePerSeat = 50.0;        // Base price per seat
static const double privateTripBasePrice = 150.0;   // Private ride price
static const double laishaBasePrice = 35.0;         // Laisha base price
static const double foodDeliveryFee = 30.0;         // Food delivery fee
```

## 🚀 Production Deployment

### Mobile App (APK)
```bash
cd royal_rides_mobile
flutter build apk --release
# APK will be in: build/app/outputs/flutter-apk/app-release.apk
```

### Admin Dashboard (Web)
```bash
cd royal_rides_admin
flutter build web --release

# Deploy to Firebase Hosting
firebase init hosting
firebase deploy
```

## 📞 Need Help?

If you encounter issues:

1. **Check Flutter Doctor**: `flutter doctor`
2. **Check Firebase Status**: `firebase projects:list`
3. **Clean and Rebuild**: `flutter clean && flutter pub get`
4. **Check Logs**: Look at console output for specific error messages

## ✅ Verification Checklist

- [ ] Flutter SDK installed and working
- [ ] Firebase project created
- [ ] Both apps configured with Firebase
- [ ] Business contact information updated
- [ ] Mobile app runs without errors
- [ ] Admin dashboard accessible
- [ ] WhatsApp integration working
- [ ] Test bookings can be submitted
- [ ] Admin can view dashboard statistics

---

**You're all set! 🎉 Royal Rides is ready to serve your students.**