import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/firebase_service.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/models/laisha_model.dart';
import '../../ride_booking/services/pricing_service.dart';

/// Laisha Service Screen
/// Handles errands, packages, and grocery delivery requests
class LaishaScreen extends StatefulWidget {
  const LaishaScreen({super.key});

  @override
  State<LaishaScreen> createState() => _LaishaScreenState();
}

class _LaishaScreenState extends State<LaishaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _itemsController = TextEditingController();
  final _instructionsController = TextEditingController();

  String _serviceType = AppConstants.laishaBuyItems;
  String _pickupLocation = AppConstants.locationOptions.first;
  String _dropoffLocation = AppConstants.locationOptions.first;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _itemsController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isGuest) {
      _customerNameController.text = authProvider.displayName;
      if (authProvider.phoneNumber.isNotEmpty) {
        _customerPhoneController.text = authProvider.phoneNumber;
      }
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final requestId = const Uuid().v4();

      // Parse items list
      List<String> itemsList = _itemsController.text
          .split('\n')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();

      final request = LaishaModel(
        id: requestId,
        userId: authProvider.isGuest ? null : authProvider.user?.uid,
        customerName: _customerNameController.text.trim(),
        customerPhone: _customerPhoneController.text.trim(),
        customerEmail: authProvider.email.isNotEmpty ? authProvider.email : null,
        serviceType: _serviceType,
        itemsList: itemsList,
        pickupLocation: _pickupLocation,
        dropoffLocation: _dropoffLocation,
        specialInstructions: _instructionsController.text.trim(),
        estimatedPrice: AppConstants.laishaBasePrice,
        status: AppConstants.statusPending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await FirebaseService.instance.firestore
          .collection(AppConstants.laishaCollection)
          .doc(requestId)
          .set(request.toFirestore());

      _showSnackBar('Laisha request submitted successfully!');
      context.pop();
    } catch (e) {
      _showSnackBar('Failed to submit request: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorColor : AppTheme.successColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laisha Service'),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Service Type Selection
                    _buildServiceTypeSection(),
                    
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Customer Information
                    _buildCustomerInfoSection(),
                    
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Service Details
                    _buildServiceDetailsSection(),
                    
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Pricing Info
                    _buildPricingInfo(),
                  ],
                ),
              ),
            ),
            
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: LoadingButton(
                onPressed: _submitRequest,
                isLoading: _isLoading,
                child: const Text('Submit Request'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Service Type', style: AppTheme.headingSmall),
        const SizedBox(height: AppTheme.spacingM),
        
        ...['buy_items', 'send_package', 'receive_package'].map((type) {
          String title = type == 'buy_items' ? 'Buy Items' :
                        type == 'send_package' ? 'Send Package' : 'Receive Package';
          String subtitle = type == 'buy_items' ? 'Groceries, shopping, errands' :
                           type == 'send_package' ? 'Send documents or packages' : 'Receive deliveries';
          
          return RadioListTile<String>(
            title: Text(title, style: AppTheme.bodyMedium),
            subtitle: Text(subtitle, style: AppTheme.bodySmall),
            value: type,
            groupValue: _serviceType,
            onChanged: (value) {
              setState(() {
                _serviceType = value!;
              });
            },
          );
        }),
      ],
    );
  }

  Widget _buildCustomerInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Customer Information', style: AppTheme.headingSmall),
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _customerNameController,
          label: 'Full Name',
          validator: (value) => value?.isEmpty ?? true ? 'Please enter your name' : null,
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _customerPhoneController,
          label: 'Phone Number',
          keyboardType: TextInputType.phone,
          validator: (value) => value?.isEmpty ?? true ? 'Please enter your phone' : null,
        ),
      ],
    );
  }

  Widget _buildServiceDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Service Details', style: AppTheme.headingSmall),
        const SizedBox(height: AppTheme.spacingM),
        
        DropdownButtonFormField<String>(
          value: _pickupLocation,
          decoration: const InputDecoration(labelText: 'Pickup Location'),
          items: AppConstants.locationOptions.map((location) {
            return DropdownMenuItem(value: location, child: Text(location));
          }).toList(),
          onChanged: (value) => setState(() => _pickupLocation = value!),
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        DropdownButtonFormField<String>(
          value: _dropoffLocation,
          decoration: const InputDecoration(labelText: 'Drop-off Location'),
          items: AppConstants.locationOptions.map((location) {
            return DropdownMenuItem(value: location, child: Text(location));
          }).toList(),
          onChanged: (value) => setState(() => _dropoffLocation = value!),
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _itemsController,
          label: 'Items/Package Details',
          maxLines: 4,
          hintText: 'List items or describe package (one per line)...',
          validator: (value) => value?.isEmpty ?? true ? 'Please describe items/package' : null,
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _instructionsController,
          label: 'Special Instructions',
          maxLines: 3,
          hintText: 'Any special instructions...',
        ),
      ],
    );
  }

  Widget _buildPricingInfo() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pricing Information', style: AppTheme.headingSmall),
          const SizedBox(height: AppTheme.spacingM),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Base Service Fee:', style: AppTheme.bodyMedium),
              Text('K${AppConstants.laishaBasePrice.toStringAsFixed(2)}', 
                   style: AppTheme.bodyMedium),
            ],
          ),
          
          const SizedBox(height: AppTheme.spacingS),
          
          Text(
            'Final amount will be confirmed by driver based on actual requirements.',
            style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}