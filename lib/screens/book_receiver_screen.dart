import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/receiver_profile.dart';
import '../widgets/common_widgets.dart';
import '../utils/validators.dart';
import '../services/booking_service.dart';
import '../providers/auth_provider.dart';

class BookReceiverScreen extends StatefulWidget {
  final ReceiverProfile receiver;

  const BookReceiverScreen({
    super.key,
    required this.receiver,
  });

  @override
  State<BookReceiverScreen> createState() => _BookReceiverScreenState();
}

class _BookReceiverScreenState extends State<BookReceiverScreen> {
  final _formKey = GlobalKey<FormState>();
  final _parcelDescriptionController = TextEditingController();
  final _trackingNumberController = TextEditingController();
  final _notesController = TextEditingController();
  final _bookingService = BookingService();
  
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Receiver'),
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Receiver Info Card
                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Text(
                            widget.receiver.name[0],
                            style: TextStyle(color: Colors.blue.shade700),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.receiver.name,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                widget.receiver.address,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                const Text(
                  'Booking Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                
                // Parcel Description
                TextFormField(
                  controller: _parcelDescriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Parcel Description',
                    hintText: 'e.g., Amazon package, documents, etc.',
                    prefixIcon: Icon(Icons.inventory_2),
                  ),
                  validator: (value) => AppValidators.requiredValidator(value, 'Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                
                // Tracking Number
                TextFormField(
                  controller: _trackingNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Tracking Number (Optional)',
                    hintText: 'Courier tracking number',
                    prefixIcon: Icon(Icons.local_shipping),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Expected Delivery Date
                InkWell(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Expected Delivery Date',
                                style: TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                              Text(
                                DateFormat('EEEE, MMM d, y').format(_selectedDate),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Additional Notes
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Additional Notes (Optional)',
                    hintText: 'Any special instructions...',
                    prefixIcon: Icon(Icons.note),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                
                // Info Card
                Card(
                  color: Colors.amber.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.amber.shade700),
                            const SizedBox(width: 8),
                            Text(
                              'What happens next?',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.amber.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text('1. Receiver confirms your booking'),
                        const Text('2. Your parcel is delivered to the receiver'),
                        const Text('3. You collect it from the receiver'),
                        const Text('4. Rate your experience'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                PrimaryButton(
                  text: 'Confirm Booking',
                  isLoading: _isLoading,
                  onPressed: _confirmBooking,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final token = authProvider.user?.token;
      
      if (token == null) {
        if (mounted) {
          showErrorSnackBar(context, 'Authentication required. Please login again.');
        }
        return;
      }

      // Create booking
      final result = await _bookingService.createBooking(
        token: token,
        ownerId: int.parse(authProvider.user!.id),
        receiverId: int.parse(widget.receiver.userId),
        parcelDescription: _parcelDescriptionController.text.trim(),
        bookingDate: _selectedDate.toIso8601String(),
        pickupAddress: widget.receiver.address,
      );
      
      if (mounted) {
        if (result != null && result['success'] == true) {
          showSuccessSnackBar(
            context,
            result['message'] ?? 'Booking confirmed! ${widget.receiver.name} will receive your parcel.',
          );
          Navigator.of(context).popUntil((route) => route.isFirst);
        } else {
          showErrorSnackBar(context, 'Failed to create booking. Please try again.');
        }
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(context, 'Failed to create booking: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _parcelDescriptionController.dispose();
    _trackingNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
