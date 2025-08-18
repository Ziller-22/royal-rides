import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Firebase Service
/// Handles Firebase initialization and provides access to Firebase services
class FirebaseService {
  static FirebaseService? _instance;
  static FirebaseService get instance => _instance ??= FirebaseService._();
  FirebaseService._();

  // Firebase instances
  FirebaseAuth get auth => FirebaseAuth.instance;
  FirebaseFirestore get firestore => FirebaseFirestore.instance;
  FirebaseMessaging get messaging => FirebaseMessaging.instance;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Initialize Firebase
  Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      await _initializeMessaging();
      _isInitialized = true;
      print('Firebase initialized successfully');
    } catch (e) {
      print('Error initializing Firebase: $e');
      rethrow;
    }
  }

  /// Initialize Firebase Cloud Messaging
  Future<void> _initializeMessaging() async {
    try {
      // Request permission for notifications
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('User granted permission for notifications');
        
        // Get the token
        String? token = await messaging.getToken();
        if (token != null) {
          print('FCM Token: $token');
          // Store token in Firestore if user is authenticated
          await _storeFCMToken(token);
        }

        // Listen for token refresh
        messaging.onTokenRefresh.listen(_storeFCMToken);

        // Handle foreground messages
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

        // Handle background messages
        FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
      }
    } catch (e) {
      print('Error initializing messaging: $e');
    }
  }

  /// Store FCM token in Firestore
  Future<void> _storeFCMToken(String token) async {
    try {
      final user = auth.currentUser;
      if (user != null) {
        await firestore.collection('users').doc(user.uid).update({
          'fcmToken': token,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error storing FCM token: $e');
    }
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('Received foreground message: ${message.notification?.title}');
    // Handle foreground message (show local notification, update UI, etc.)
  }

  /// Handle background messages (static method required)
  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    print('Received background message: ${message.notification?.title}');
    // Handle background message
  }

  /// Get current user
  User? get currentUser => auth.currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  /// Sign out user
  Future<void> signOut() async {
    try {
      await auth.signOut();
      print('User signed out successfully');
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  /// Enable Firestore offline persistence
  Future<void> enableOfflinePersistence() async {
    try {
      await firestore.enablePersistence();
      print('Firestore offline persistence enabled');
    } catch (e) {
      print('Error enabling offline persistence: $e');
    }
  }

  /// Get a document reference
  DocumentReference doc(String path) => firestore.doc(path);

  /// Get a collection reference
  CollectionReference collection(String path) => firestore.collection(path);

  /// Create a batch write
  WriteBatch batch() => firestore.batch();

  /// Run a transaction
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction transaction) updateFunction,
  ) =>
      firestore.runTransaction(updateFunction);

  /// Get server timestamp
  FieldValue get serverTimestamp => FieldValue.serverTimestamp();
}