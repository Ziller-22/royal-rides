import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'core/theme/admin_theme.dart';
import 'core/services/firebase_service.dart';
import 'shared/providers/auth_provider.dart';
import 'shared/providers/dashboard_provider.dart';
import 'core/utils/app_router.dart';

/// Royal Rides Admin Dashboard
/// Web-based admin panel for managing Royal Rides services
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  runApp(const RoyalRidesAdminApp());
}

class RoyalRidesAdminApp extends StatelessWidget {
  const RoyalRidesAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: MaterialApp.router(
        title: 'Royal Rides Admin Dashboard',
        debugShowCheckedModeBanner: false,
        theme: AdminTheme.lightTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}