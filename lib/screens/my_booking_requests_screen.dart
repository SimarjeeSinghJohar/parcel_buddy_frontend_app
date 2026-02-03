import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/booking_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/delivery_complete_dialog.dart';

class MyBookingRequestsScreen extends StatefulWidget {
  const MyBookingRequestsScreen({super.key});

  @override
  State<MyBookingRequestsScreen> createState() => _MyBookingRequestsScreenState();
}

class _MyBookingRequestsScreenState extends State<MyBookingRequestsScreen> {
  final BookingService _bookingService = BookingService();
  List<Map<String, dynamic>> _myBookings = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMyBookings();
  }

  // Helper method to safely get booking ID as int
  int? _getBookingId(Map<String, dynamic> booking) {
    final id = booking['id'];
    if (id == null) return null;
    if (id is int) return id;
    if (id is String) return int.tryParse(id);
    return null;
  }

  Future<void> _loadMyBookings() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final token = authProvider.user?.token;

      if (token == null) {
        setState(() {
          _error = 'Authentication required';
          _isLoading = false;
        });
        return;
      }

      // Fetch bookings where user is the owner
      final bookings = await _bookingService.getBookings(
        token: token,
        role: 'owner',
      );

      if (mounted) {
        setState(() {
          _myBookings = bookings;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load bookings: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'received':
        return Colors.blue;
      case 'collected':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return Icons.pending_actions;
      case 'confirmed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      case 'received':
        return Icons.inbox;
      case 'collected':
        return Icons.done_all;
      default:
        return Icons.info;
    }
  }

  String _getStatusMessage(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return 'Waiting for receiver to accept';
      case 'confirmed':
        return '✅ Receiver has accepted!';
      case 'cancelled':
        return 'Request was cancelled';
      case 'received':
        return 'Parcel received by receiver';
      case 'collected':
        return 'Parcel collected - Completed';
      default:
        return 'Status unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Booking Requests'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMyBookings,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _myBookings.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadMyBookings,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_myBookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No booking requests yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'When you book a receiver,\nyour requests will appear here',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMyBookings,
      child: LoadingOverlay(
        isLoading: _isLoading,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _myBookings.length,
          itemBuilder: (context, index) {
            final booking = _myBookings[index];
            return _buildBookingCard(booking);
          },
        ),
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final status = booking['status'] as String?;
    final isConfirmed = status?.toLowerCase() == 'confirmed';
    final isReceived = status?.toLowerCase() == 'parcelreceived';
    final isCollected = status?.toLowerCase() == 'collected';
    final receiverId = booking['receiverId'];
    final receiverName = booking['receiverName'] ?? 'Unknown Receiver';
    final receiverEmail = booking['receiverEmail'];
    final receiverPhone = booking['receiverPhone'];
    final parcelDescription = booking['parcelDescription'] ?? 'No description';
    final pickupAddress = booking['pickupAddress'] ?? 'No address';
    final bookingDate = booking['bookingDate'];
    final createdAt = booking['createdAt'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Booking with $receiverName',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getStatusColor(status),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(status),
                              size: 14,
                              color: _getStatusColor(status),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              status?.toUpperCase() ?? 'UNKNOWN',
                              style: TextStyle(
                                color: _getStatusColor(status),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (createdAt != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatDateTime(createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            // Status message for confirmed bookings
            if (isConfirmed) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.celebration, color: Colors.green.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _getStatusMessage(status),
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Status message for received bookings
            if (isReceived) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.inventory_2, color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '📦 Parcel is ready for collection!',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const Divider(height: 24),

            // Receiver contact info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.purple.shade100,
                    radius: 24,
                    child: Text(
                      receiverName[0].toUpperCase(),
                      style: TextStyle(
                        color: Colors.purple.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          receiverName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (receiverEmail != null) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.email, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  receiverEmail,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (receiverPhone != null) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.phone, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                receiverPhone,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Parcel details
            _buildDetailRow(
              icon: Icons.inventory_2,
              label: 'Parcel Description',
              value: parcelDescription,
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              icon: Icons.location_on,
              label: 'Pickup Address',
              value: pickupAddress,
            ),
            const SizedBox(height: 8),
            if (bookingDate != null)
              _buildDetailRow(
                icon: Icons.calendar_today,
                label: 'Booking Date',
                value: _formatDate(bookingDate),
              ),

            // Mark as Collected button for received bookings
            if (isReceived) ...[
              const Divider(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final id = _getBookingId(booking);
                    if (id != null && receiverId != null) {
                      _showDeliveryCompleteDialog(
                        bookingId: id,
                        receiverId: receiverId is int ? receiverId : int.tryParse(receiverId.toString()) ?? 0,
                        receiverName: receiverName,
                        parcelDescription: parcelDescription,
                      );
                    }
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Mark as Collected'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],

            // Completed message for collected bookings
            if (isCollected) ...[
              const Divider(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade50, Colors.blue.shade50],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purple.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.celebration, color: Colors.purple.shade700, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Delivery Completed!',
                            style: TextStyle(
                              color: Colors.purple.shade900,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Icon(Icons.check_circle, color: Colors.green.shade600, size: 24),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Thank you for using Parcel Buddy! 🎉',
                      style: TextStyle(
                        color: Colors.purple.shade700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDateTime(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        if (difference.inHours == 0) {
          if (difference.inMinutes == 0) {
            return 'Just now';
          }
          return '${difference.inMinutes}m ago';
        }
        return '${difference.inHours}h ago';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return DateFormat('MMM d').format(date);
      }
    } catch (e) {
      return '';
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('EEEE, MMM d, y').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  void _showDeliveryCompleteDialog({
    required int bookingId,
    required int receiverId,
    required String receiverName,
    required String parcelDescription,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeliveryCompleteDialog(
        bookingId: bookingId,
        receiverId: receiverId,
        receiverName: receiverName,
        parcelDescription: parcelDescription,
        onCompleted: () async {
          // Mark as collected after rating is submitted
          await _markAsCollected(bookingId);
        },
      ),
    );
  }

  Future<void> _markAsCollected(int bookingId) async {
    final authProvider = context.read<AuthProvider>();
    final token = authProvider.user?.token;

    if (token == null) return;

    setState(() => _isLoading = true);

    try {
      final result = await _bookingService.updateBookingStatus(
        token: token,
        bookingId: bookingId,
        status: 'collected',
      );

      if (mounted) {
        if (result != null && result['success'] == true) {
          showSuccessSnackBar(
            context,
            '✅ Parcel marked as collected! Transaction complete.',
          );
          _loadMyBookings(); // Reload the list
        } else {
          showErrorSnackBar(context, 'Failed to update booking status');
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(context, 'Error: ${e.toString()}');
        setState(() => _isLoading = false);
      }
    }
  }
}
