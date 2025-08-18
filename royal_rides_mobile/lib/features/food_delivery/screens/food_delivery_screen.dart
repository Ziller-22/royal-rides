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
import '../../../shared/models/food_delivery_model.dart';

/// Food Delivery Screen
/// Handles food delivery requests from restaurants
class FoodDeliveryScreen extends StatefulWidget {
  const FoodDeliveryScreen({super.key});

  @override
  State<FoodDeliveryScreen> createState() => _FoodDeliveryScreenState();
}

class _FoodDeliveryScreenState extends State<FoodDeliveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _orderDetailsController = TextEditingController();
  final _orderAmountController = TextEditingController();
  final _deliveryAddressController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedRestaurant = AppConstants.popularRestaurants.first;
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
    _orderDetailsController.dispose();
    _orderAmountController.dispose();
    _deliveryAddressController.dispose();
    _notesController.dispose();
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

  double get _totalAmount {
    double orderAmount = double.tryParse(_orderAmountController.text) ?? 0.0;
    return orderAmount + AppConstants.foodDeliveryFee;
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final orderId = const Uuid().v4();
      double orderAmount = double.tryParse(_orderAmountController.text) ?? 0.0;

      final order = FoodDeliveryModel(
        id: orderId,
        userId: authProvider.isGuest ? null : authProvider.user?.uid,
        customerName: _customerNameController.text.trim(),
        customerPhone: _customerPhoneController.text.trim(),
        customerEmail: authProvider.email.isNotEmpty ? authProvider.email : null,
        restaurant: _selectedRestaurant,
        orderDetails: _orderDetailsController.text.trim(),
        orderAmount: orderAmount,
        deliveryFee: AppConstants.foodDeliveryFee,
        totalAmount: _totalAmount,
        deliveryAddress: _deliveryAddressController.text.trim(),
        status: AppConstants.statusPending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        customerNotes: _notesController.text.trim(),
      );

      await FirebaseService.instance.firestore
          .collection(AppConstants.foodDeliveryCollection)
          .doc(orderId)
          .set(order.toFirestore());

      _showSnackBar('Food delivery order submitted successfully!');
      context.pop();
    } catch (e) {
      _showSnackBar('Failed to submit order: $e', isError: true);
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
        title: const Text('Food Delivery'),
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
                    // Customer Information
                    _buildCustomerInfoSection(),
                    
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Order Details
                    _buildOrderDetailsSection(),
                    
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Delivery Information
                    _buildDeliveryInfoSection(),
                    
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Pricing Summary
                    _buildPricingSummary(),
                  ],
                ),
              ),
            ),
            
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: LoadingButton(
                onPressed: _submitOrder,
                isLoading: _isLoading,
                child: Text('Order Now - K${_totalAmount.toStringAsFixed(2)}'),
              ),
            ),
          ],
        ),
      ),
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

  Widget _buildOrderDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order Details', style: AppTheme.headingSmall),
        const SizedBox(height: AppTheme.spacingM),
        
        DropdownButtonFormField<String>(
          value: _selectedRestaurant,
          decoration: const InputDecoration(labelText: 'Restaurant'),
          items: AppConstants.popularRestaurants.map((restaurant) {
            return DropdownMenuItem(value: restaurant, child: Text(restaurant));
          }).toList(),
          onChanged: (value) => setState(() => _selectedRestaurant = value!),
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _orderDetailsController,
          label: 'Order Details',
          maxLines: 4,
          hintText: 'Describe your order in detail...',
          validator: (value) => value?.isEmpty ?? true ? 'Please describe your order' : null,
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _orderAmountController,
          label: 'Order Amount (K)',
          keyboardType: TextInputType.number,
          hintText: 'Enter amount if known (optional)',
          onChanged: (value) => setState(() {}), // Trigger rebuild for total calculation
        ),
        
        if (_selectedRestaurant == 'Other' || _selectedRestaurant == 'Local Restaurant') ...[
          const SizedBox(height: AppTheme.spacingS),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.warningColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppTheme.warningColor),
                const SizedBox(width: AppTheme.spacingS),
                Expanded(
                  child: Text(
                    'Driver will contact you to confirm order and pricing',
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.warningColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDeliveryInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Delivery Information', style: AppTheme.headingSmall),
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _deliveryAddressController,
          label: 'Delivery Address',
          maxLines: 2,
          hintText: 'Enter your complete delivery address...',
          validator: (value) => value?.isEmpty ?? true ? 'Please enter delivery address' : null,
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _notesController,
          label: 'Additional Notes',
          maxLines: 2,
          hintText: 'Any special instructions...',
        ),
      ],
    );
  }

  Widget _buildPricingSummary() {
    double orderAmount = double.tryParse(_orderAmountController.text) ?? 0.0;
    
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pricing Summary', style: AppTheme.headingSmall),
          const SizedBox(height: AppTheme.spacingM),
          
          if (orderAmount > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order Amount:', style: AppTheme.bodyMedium),
                Text('K${orderAmount.toStringAsFixed(2)}', style: AppTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: AppTheme.spacingS),
          ],
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Delivery Fee:', style: AppTheme.bodyMedium),
              Text('K${AppConstants.foodDeliveryFee.toStringAsFixed(2)}', 
                   style: AppTheme.bodyMedium),
            ],
          ),
          
          if (orderAmount > 0) ...[
            const SizedBox(height: AppTheme.spacingS),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Amount:', style: AppTheme.headingSmall),
                Text('K${_totalAmount.toStringAsFixed(2)}', 
                     style: AppTheme.headingSmall.copyWith(color: AppTheme.primaryColor)),
              ],
            ),
          ],
          
          const SizedBox(height: AppTheme.spacingS),
          
          Text(
            orderAmount == 0 
              ? 'Final amount will be confirmed by driver after order verification'
              : 'Amount may be adjusted after order verification',
            style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}