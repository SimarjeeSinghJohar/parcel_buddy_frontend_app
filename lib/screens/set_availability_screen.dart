import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../widgets/common_widgets.dart';
import '../utils/validators.dart';
import '../services/availability_service.dart';
import '../providers/auth_provider.dart';

class SetAvailabilityScreen extends StatefulWidget {
  const SetAvailabilityScreen({super.key});

  @override
  State<SetAvailabilityScreen> createState() => _SetAvailabilityScreenState();
}

class _SetAvailabilityScreenState extends State<SetAvailabilityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _maxParcelsController = TextEditingController(text: '5');
  final _availabilityService = AvailabilityService();
  
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Your Availability'),
        centerTitle: true,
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
                const Text(
                  'Let others know when you can receive parcels',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                
                // Date Selection
                _buildDateSelector(),
                const SizedBox(height: 16),
                
                // Time Range Selection
                Row(
                  children: [
                    Expanded(child: _buildTimeSelector('Start Time', _startTime, true)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTimeSelector('End Time', _endTime, false)),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Address
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Pickup Address',
                    prefixIcon: Icon(Icons.location_on),
                    helperText: 'Where parcel owners can collect from you',
                  ),
                  validator: (value) => AppValidators.requiredValidator(value, 'Address'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                
                // Max Parcels
                TextFormField(
                  controller: _maxParcelsController,
                  decoration: const InputDecoration(
                    labelText: 'Max Parcels',
                    prefixIcon: Icon(Icons.inventory_2),
                    helperText: 'Maximum number of parcels you can hold',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Required';
                    if (int.tryParse(value) == null || int.parse(value) < 1) {
                      return 'Must be at least 1';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                
                PrimaryButton(
                  text: 'Save Availability',
                  isLoading: _isLoading,
                  onPressed: _saveAvailability,
                ),
                const SizedBox(height: 16),
                
                // Info Card
                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.blue.shade700),
                            const SizedBox(width: 8),
                            Text(
                              'How it works',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text('• Others can book you to receive their parcels'),
                        const Text('• You receive the parcel during delivery'),
                        const Text('• Hold it until the owner collects from you'),
                        const Text('• Get rated and earn reputation!'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return InkWell(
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
                  const Text('Date', style: TextStyle(fontSize: 12, color: Colors.grey)),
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
    );
  }

  Widget _buildTimeSelector(String label, TimeOfDay time, bool isStart) {
    return InkWell(
      onTap: () => _selectTime(isStart),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.access_time, size: 20),
                const SizedBox(width: 8),
                Text(
                  time.format(context),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  Future<void> _saveAvailability() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate time range
    final start = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _startTime.hour, _startTime.minute);
    final end = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _endTime.hour, _endTime.minute);
    
    if (!end.isAfter(start)) {
      showErrorSnackBar(context, 'End time must be after start time');
      return;
    }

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

      // Format times as HH:mm
      final startTimeStr = '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}';
      final endTimeStr = '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}';
      
      // Get user location (latitude/longitude)
      final latitude = authProvider.user?.latitude ?? 0.0;
      final longitude = authProvider.user?.longitude ?? 0.0;
      
      final result = await _availabilityService.createAvailability(
        token: token,
        userId: authProvider.user!.id,
        name: authProvider.user!.name,
        date: _selectedDate,
        startTime: startTimeStr,
        endTime: endTimeStr,
        address: _addressController.text.trim(),
        maxParcels: int.parse(_maxParcelsController.text),
        latitude: latitude,
        longitude: longitude,
      );
      
      if (mounted) {
        if (result != null && result['success'] == true) {
          showSuccessSnackBar(context, result['message'] ?? 'Availability saved successfully!');
          Navigator.pop(context, true); // Return true to indicate success
        } else {
          showErrorSnackBar(context, 'Failed to save availability. Please try again.');
        }
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(context, 'Failed to save availability: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _maxParcelsController.dispose();
    super.dispose();
  }
}
