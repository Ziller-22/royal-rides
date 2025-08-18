import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../shared/providers/auth_provider.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/ride_booking/screens/ride_booking_screen.dart';
import '../../features/laisha/screens/laisha_screen.dart';
import '../../features/food_delivery/screens/food_delivery_screen.dart';
import '../../features/history/screens/history_screen.dart';
import '../../features/profile/screens/profile_screen.dart';

/// App Router Configuration
/// Handles navigation and routing throughout the Royal Rides app
class AppRouter {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String rideBooking = '/ride-booking';
  static const String laisha = '/laisha';
  static const String foodDelivery = '/food-delivery';
  static const String history = '/history';
  static const String profile = '/profile';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    redirect: _redirect,
    routes: [
      // Splash Screen
      GoRoute(
        path: splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Welcome Screen
      GoRoute(
        path: welcome,
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),

      // Authentication Routes
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Main App Routes
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      // Service Routes
      GoRoute(
        path: rideBooking,
        name: 'ride-booking',
        builder: (context, state) => const RideBookingScreen(),
      ),
      GoRoute(
        path: laisha,
        name: 'laisha',
        builder: (context, state) => const LaishaScreen(),
      ),
      GoRoute(
        path: foodDelivery,
        name: 'food-delivery',
        builder: (context, state) => const FoodDeliveryScreen(),
      ),

      // User Routes (require authentication)
      GoRoute(
        path: history,
        name: 'history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: profile,
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => _ErrorScreen(error: state.error),
  );

  /// Redirect logic for authentication and authorization
  static String? _redirect(BuildContext context, GoRouterState state) {
    final authProvider = context.read<AuthProvider>();
    final isLoggedIn = authProvider.isAuthenticated;
    final isGuest = authProvider.isGuest;
    final currentLocation = state.uri.toString();

    // If on splash screen, let it handle the navigation
    if (currentLocation == splash) {
      return null;
    }

    // If user is not authenticated and not guest, and trying to access protected routes
    if (!isLoggedIn && !isGuest && _isProtectedRoute(currentLocation)) {
      return welcome;
    }

    // If trying to access history or profile as guest
    if (isGuest && _requiresAuthentication(currentLocation)) {
      return login;
    }

    // If authenticated user is trying to access auth screens, redirect to home
    if (isLoggedIn && _isAuthRoute(currentLocation)) {
      return home;
    }

    return null;
  }

  /// Check if route is protected (requires authentication or guest mode)
  static bool _isProtectedRoute(String route) {
    const protectedRoutes = [
      home,
      rideBooking,
      laisha,
      foodDelivery,
      history,
      profile,
    ];
    return protectedRoutes.contains(route);
  }

  /// Check if route requires full authentication (not guest)
  static bool _requiresAuthentication(String route) {
    const authRequiredRoutes = [
      history,
      profile,
    ];
    return authRequiredRoutes.contains(route);
  }

  /// Check if route is an authentication route
  static bool _isAuthRoute(String route) {
    const authRoutes = [
      welcome,
      login,
      register,
    ];
    return authRoutes.contains(route);
  }
}

/// Error Screen for navigation errors
class _ErrorScreen extends StatelessWidget {
  final Exception? error;

  const _ErrorScreen({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Oops! Something went wrong.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error?.toString() ?? 'Unknown error occurred',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRouter.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}