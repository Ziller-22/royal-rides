import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_router.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/app_provider.dart';

/// Home Screen
/// Main dashboard showing service options and driver status
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Listen for driver status updates from Firebase
    // This would be implemented with a stream listener in a real app
  }

  /// Launch WhatsApp with business number
  Future<void> _contactDriverWhatsApp() async {
    final url = 'https://wa.me/${AppConstants.businessWhatsApp}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  /// Launch phone dialer with business number
  Future<void> _contactDriverPhone() async {
    final url = 'tel:${AppConstants.businessPhone}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            _buildHeader(),
            
            // Driver Status Section
            _buildDriverStatus(),
            
            // Services Section
            Expanded(
              child: _buildServices(),
            ),
            
            // Contact Driver FAB
            _buildContactDriverFAB(),
          ],
        ),
      ),
    );
  }

  /// Build header section with welcome message and profile
  Widget _buildHeader() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Container(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withOpacity(0.1),
                Colors.white,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome to',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      AppConstants.appName,
                      style: AppTheme.headingLarge.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    Text(
                      'Hello, ${authProvider.displayName}!',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Profile/Menu Button
              GestureDetector(
                onTap: () {
                  if (authProvider.canAccessHistory) {
                    context.go(AppRouter.profile);
                  } else {
                    context.go(AppRouter.login);
                  }
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    authProvider.isGuest ? Icons.person_outline : Icons.person,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build driver status section
  Widget _buildDriverStatus() {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return Container(
          margin: const EdgeInsets.all(AppTheme.spacingL),
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: AppTheme.cardDecoration,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: appProvider.driverStatusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Text(
                'Driver Status: ',
                style: AppTheme.bodyMedium,
              ),
              Text(
                appProvider.driverStatusText,
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: appProvider.driverStatusColor,
                ),
              ),
              const Spacer(),
              if (appProvider.isDriverAvailable)
                Text(
                  'ETA: ${appProvider.getEstimatedWaitTime()}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Build services section with main service cards
  Widget _buildServices() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Our Services',
            style: AppTheme.headingMedium,
          ),
          
          const SizedBox(height: AppTheme.spacingM),
          
          Text(
            'Choose from our reliable services designed for students',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          
          const SizedBox(height: AppTheme.spacingL),
          
          Expanded(
            child: GridView.count(
              crossAxisCount: 1,
              childAspectRatio: 3.5,
              mainAxisSpacing: AppTheme.spacingM,
              children: [
                _ServiceCard(
                  icon: Icons.directions_car,
                  title: 'Ride Booking',
                  description: 'Safe and reliable transportation around campus and town',
                  color: Colors.blue,
                  onTap: () => context.go(AppRouter.rideBooking),
                ),
                _ServiceCard(
                  icon: Icons.shopping_bag,
                  title: 'Laisha',
                  description: 'Errands, packages, and grocery delivery services',
                  color: Colors.green,
                  onTap: () => context.go(AppRouter.laisha),
                ),
                _ServiceCard(
                  icon: Icons.restaurant,
                  title: 'Food Delivery',
                  description: 'Fresh meals from your favorite restaurants',
                  color: Colors.orange,
                  onTap: () => context.go(AppRouter.foodDelivery),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build floating contact driver button
  Widget _buildContactDriverFAB() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _contactDriverWhatsApp,
              icon: const Icon(Icons.message),
              label: const Text('WhatsApp Driver'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _contactDriverPhone,
              icon: const Icon(Icons.call),
              label: const Text('Call Driver'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Service Card Widget
class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        final isAvailable = appProvider.isServiceAvailable(title.toLowerCase());
        
        return GestureDetector(
          onTap: isAvailable ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
              border: Border.all(
                color: isAvailable 
                  ? color.withOpacity(0.3) 
                  : AppTheme.borderColor,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Opacity(
              opacity: isAvailable ? 1.0 : 0.6,
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 28,
                    ),
                  ),
                  
                  const SizedBox(width: AppTheme.spacingM),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: AppTheme.headingSmall.copyWith(
                            color: isAvailable 
                              ? AppTheme.textPrimary 
                              : AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAvailable 
                            ? description 
                            : 'Service currently unavailable',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  
                  Icon(
                    Icons.arrow_forward_ios,
                    color: isAvailable 
                      ? AppTheme.textSecondary 
                      : AppTheme.textSecondary.withOpacity(0.5),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}