import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/firebase_service.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/models/ride_model.dart';
import '../services/pricing_service.dart';

/// Ride Booking Screen
/// Allows users to book rides with dynamic pricing
class RideBookingScreen extends StatefulWidget {
  const RideBookingScreen({super.key});

  @override
  State<RideBookingScreen> createState() => _RideBookingScreenState();
}

class _RideBookingScreenState extends State<RideBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _selectedDate;
  String? _selectedTime;
  String _pickupLocation = AppConstants.locationOptions.first;
  String _dropoffLocation = AppConstants.locationOptions.first;
  int _numberOfSeats = 1;
  bool _isPrivateRide = false;
  bool _isRoundTrip = false;
  bool _isLoading = false;

  double _totalPrice = 0.0;
  double _discount = 0.0;
  double _originalPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _calculatePrice();
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Initialize form with user data if available
  void _initializeForm() {
    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isGuest) {
      _customerNameController.text = authProvider.displayName;
      if (authProvider.phoneNumber.isNotEmpty) {
        _customerPhoneController.text = authProvider.phoneNumber;
      }
    }
  }

  /// Calculate ride price based on selections
  void _calculatePrice() {
    final pricing = PricingService.calculateRidePrice(
      numberOfSeats: _numberOfSeats,
      isPrivateRide: _isPrivateRide,
      isRoundTrip: _isRoundTrip,
    );

    setState(() {
      _totalPrice = pricing.totalPrice;
      _discount = pricing.discount;
      _originalPrice = pricing.originalPrice;
    });
  }

  /// Select date for ride
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  /// Submit ride booking request
  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      _showSnackBar('Please select date and time', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final rideId = const Uuid().v4();

      final ride = RideModel(
        id: rideId,
        userId: authProvider.isGuest ? null : authProvider.user?.uid,
        customerName: _customerNameController.text.trim(),
        customerPhone: _customerPhoneController.text.trim(),
        customerEmail: authProvider.email.isNotEmpty ? authProvider.email : null,
        requestedDate: _selectedDate!,
        requestedTime: _selectedTime!,
        pickupLocation: _pickupLocation,
        dropoffLocation: _dropoffLocation,
        numberOfSeats: _numberOfSeats,
        isPrivateRide: _isPrivateRide,
        isRoundTrip: _isRoundTrip,
        totalPrice: _totalPrice,
        discount: _discount,
        status: AppConstants.statusPending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        customerNotes: _notesController.text.trim(),
      );

      // Save to Firestore
      await FirebaseService.instance.firestore
          .collection(AppConstants.ridesCollection)
          .doc(rideId)
          .set(ride.toFirestore());

      // Show success message
      _showSnackBar('Ride booking submitted successfully!');
      
      // Navigate back
      context.pop();
    } catch (e) {
      _showSnackBar('Failed to submit booking: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Show snack bar message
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
        title: const Text('Book a Ride'),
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
                    
                    // Ride Details
                    _buildRideDetailsSection(),
                    
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Pricing Summary
                    _buildPricingSummary(),
                    
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Additional Notes
                    _buildNotesSection(),
                  ],
                ),
              ),
            ),
            
            // Submit Button
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: LoadingButton(
                onPressed: _submitBooking,
                isLoading: _isLoading,
                child: Text('Book Ride - K${_totalPrice.toStringAsFixed(2)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build customer information section
  Widget _buildCustomerInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Information',
          style: AppTheme.headingSmall,
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _customerNameController,
          label: 'Full Name',
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Please enter your full name';
            }
            return null;
          },
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _customerPhoneController,
          label: 'Phone Number',
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Please enter your phone number';
            }
            if (value!.length < AppConstants.minPhoneNumberLength) {
              return 'Please enter a valid phone number';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Build ride details section
  Widget _buildRideDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ride Details',
          style: AppTheme.headingSmall,
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        // Date and Time Selection
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.borderColor),
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedDate != null 
                          ? DateFormat('MMM dd, yyyy').format(_selectedDate!)
                          : 'Select Date',
                        style: AppTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: AppTheme.spacingM),
            
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedTime,
                decoration: const InputDecoration(
                  labelText: 'Time',
                ),
                items: AppConstants.defaultTimeSlots.map((time) {
                  return DropdownMenuItem(
                    value: time,
                    child: Text(time),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedTime = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select time';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        // Location Selection
        DropdownButtonFormField<String>(
          value: _pickupLocation,
          decoration: const InputDecoration(
            labelText: 'Pickup Location',
          ),
          items: AppConstants.locationOptions.map((location) {
            return DropdownMenuItem(
              value: location,
              child: Text(location),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _pickupLocation = value!;
            });
          },
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        DropdownButtonFormField<String>(
          value: _dropoffLocation,
          decoration: const InputDecoration(
            labelText: 'Drop-off Location',
          ),
          items: AppConstants.locationOptions.map((location) {
            return DropdownMenuItem(
              value: location,
              child: Text(location),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _dropoffLocation = value!;
            });
          },
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        // Number of Seats
        Row(
          children: [
            Text(
              'Number of Seats: ',
              style: AppTheme.bodyMedium,
            ),
            const Spacer(),
            IconButton(
              onPressed: _numberOfSeats > 1 ? () {
                setState(() {
                  _numberOfSeats--;
                  _calculatePrice();
                });
              } : null,
              icon: const Icon(Icons.remove),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingM,
                vertical: AppTheme.spacingS,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.borderColor),
                borderRadius: BorderRadius.circular(AppTheme.radiusS),
              ),
              child: Text(
                _numberOfSeats.toString(),
                style: AppTheme.bodyMedium,
              ),
            ),
            IconButton(
              onPressed: _numberOfSeats < AppConstants.maxSeats ? () {
                setState(() {
                  _numberOfSeats++;
                  _calculatePrice();
                });
              } : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        // Options
        CheckboxListTile(
          title: Text('Private Ride', style: AppTheme.bodyMedium),
          subtitle: Text(
            'Book the entire vehicle for yourself',
            style: AppTheme.bodySmall,
          ),
          value: _isPrivateRide,
          onChanged: (value) {
            setState(() {
              _isPrivateRide = value ?? false;
              _calculatePrice();
            });
          },
        ),
        
        CheckboxListTile(
          title: Text('Round Trip', style: AppTheme.bodyMedium),
          subtitle: Text(
            '10% discount on total fare',
            style: AppTheme.bodySmall,
          ),
          value: _isRoundTrip,
          onChanged: (value) {
            setState(() {
              _isRoundTrip = value ?? false;
              _calculatePrice();
            });
          },
        ),
      ],
    );
  }

  /// Build pricing summary section
  Widget _buildPricingSummary() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pricing Summary',
            style: AppTheme.headingSmall,
          ),
          
          const SizedBox(height: AppTheme.spacingM),
          
          if (_originalPrice != _totalPrice) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Original Price:', style: AppTheme.bodyMedium),
                Text(
                  'K${_originalPrice.toStringAsFixed(2)}',
                  style: AppTheme.bodyMedium.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.spacingS),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Discount:', style: AppTheme.bodyMedium),
                Text(
                  '-K${_discount.toStringAsFixed(2)}',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.successColor,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.spacingS),
            
            const Divider(),
          ],
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Price:',
                style: AppTheme.headingSmall,
              ),
              Text(
                'K${_totalPrice.toStringAsFixed(2)}',
                style: AppTheme.headingSmall.copyWith(
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build notes section
  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Notes (Optional)',
          style: AppTheme.headingSmall,
        ),
        
        const SizedBox(height: AppTheme.spacingM),
        
        CustomTextField(
          controller: _notesController,
          label: 'Special Instructions',
          maxLines: 3,
          hintText: 'Any special instructions for the driver...',
        ),
      ],
    );
  }
}