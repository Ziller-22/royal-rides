import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_router.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/app_provider.dart';

/// Welcome Screen
/// First screen shown to new users
/// Provides options to sign in, register, or continue as guest
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _markFirstLaunchComplete();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// Setup animations for welcome screen
  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

    _animationController.forward();
  }

  /// Mark first launch as complete
  void _markFirstLaunchComplete() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().completeFirstLaunch();
    });
  }

  /// Continue as guest
  Future<void> _continueAsGuest() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.continueAsGuest();
    
    if (mounted) {
      context.go(AppRouter.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        const SizedBox(height: AppTheme.spacingXxl),
                        
                        // Hero Section
                        Expanded(
                          flex: 3,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // App Logo
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryColor.withOpacity(0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.directions_car,
                                  size: 50,
                                  color: Colors.white,
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingL),
                              
                              // Welcome Text
                              Text(
                                'Welcome to',
                                style: AppTheme.headingMedium.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingS),
                              
                              Text(
                                AppConstants.appName,
                                style: AppTheme.headingLarge.copyWith(
                                  color: AppTheme.primaryColor,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingS),
                              
                              Text(
                                'by ${AppConstants.companyName}',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingL),
                              
                              // Description
                              Text(
                                'Your trusted partner for student transportation, errands, and food delivery services.',
                                textAlign: TextAlign.center,
                                style: AppTheme.bodyLarge.copyWith(
                                  color: AppTheme.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Features Section
                        Expanded(
                          flex: 2,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _FeatureCard(
                                      icon: Icons.directions_car,
                                      title: 'Ride Booking',
                                      description: 'Safe & reliable rides',
                                    ),
                                  ),
                                  const SizedBox(width: AppTheme.spacingM),
                                  Expanded(
                                    child: _FeatureCard(
                                      icon: Icons.shopping_bag,
                                      title: 'Laisha',
                                      description: 'Errands & packages',
                                    ),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: AppTheme.spacingM),
                              
                              _FeatureCard(
                                icon: Icons.restaurant,
                                title: 'Food Delivery',
                                description: 'Fresh meals delivered fast',
                                isWide: true,
                              ),
                            ],
                          ),
                        ),
                        
                        // Action Buttons
                        Expanded(
                          flex: 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Sign In Button
                              SizedBox(
                                width: double.infinity,
                                height: AppConstants.buttonHeight,
                                child: ElevatedButton(
                                  onPressed: () => context.go(AppRouter.login),
                                  child: const Text('Sign In'),
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingM),
                              
                              // Create Account Button
                              SizedBox(
                                width: double.infinity,
                                height: AppConstants.buttonHeight,
                                child: OutlinedButton(
                                  onPressed: () => context.go(AppRouter.register),
                                  child: const Text('Create Account'),
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingM),
                              
                              // Continue as Guest Button
                              TextButton(
                                onPressed: _continueAsGuest,
                                child: Text(
                                  'Continue as Guest',
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.textSecondary,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingL),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Feature Card Widget
class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isWide;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    this.isWide = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: isWide
          ? Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTheme.headingSmall.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: AppTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  title,
                  style: AppTheme.headingSmall.copyWith(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
    );
  }
}