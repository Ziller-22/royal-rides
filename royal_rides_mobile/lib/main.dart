import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/theme/app_theme.dart';
import 'core/services/firebase_service.dart';
import 'shared/providers/auth_provider.dart';
import 'shared/providers/app_provider.dart';
import 'core/utils/app_router.dart';

/// Main entry point for Royal Rides Mobile App
/// Initializes Firebase, sets up providers, and configures the app
void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await FirebaseService.instance.initialize();

  // Run the app
  runApp(const RoyalRidesApp());
}

/// Root widget for Royal Rides App
class RoyalRidesApp extends StatelessWidget {
  const RoyalRidesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Authentication provider
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        
        // App state provider
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return MaterialApp.router(
            title: 'Royal Rides by Zenoworks',
            debugShowCheckedModeBanner: false,
            
            // Theme configuration
            theme: AppTheme.lightTheme,
            
            // Router configuration
            routerConfig: AppRouter.router,
            
            // Builder for additional configuration
            builder: (context, child) {
              return MediaQuery(
                // Ensure text scaling doesn't break UI
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(
                    MediaQuery.of(context).textScaler.scale(1.0).clamp(0.8, 1.2),
                  ),
                ),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}