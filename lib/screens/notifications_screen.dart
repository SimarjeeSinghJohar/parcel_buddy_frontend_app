import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/booking_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/handover_complete_dialog.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final BookingService _bookingService = BookingService();
  List<Map<String, dynamic>> _receiverRequests = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReceiverRequests();
  }

  // Helper method to safely get booking ID as int
  int? _getBookingId(Map<String, dynamic> booking) {
    final id = booking['id'];
    if (id == null) return null;
    if (id is int) return id;
    if (id is String) return int.tryParse(id);
    return null;
  }

  Future<void> _loadReceiverRequests() async {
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

      // Fetch bookings where user is the receiver
      final bookings = await _bookingService.getBookings(
        token: token,
        role: 'receiver',
      );

      if (mounted) {
        setState(() {
          _receiverRequests = bookings;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load notifications: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleBookingAction(int bookingId, String action) async {
    final authProvider = context.read<AuthProvider>();
    final token = authProvider.user?.token;

    if (token == null) return;

    setState(() => _isLoading = true);

    try {
      Map<String, dynamic>? result;

      if (action == 'accept') {
        result = await _bookingService.confirmBooking(
          token: token,
          bookingId: bookingId,
        );
      } else if (action == 'reject') {
        result = await _bookingService.updateBookingStatus(
          token: token,
          bookingId: bookingId,
          status: 'cancelled',
        );
      } else if (action == 'received') {
        result = await _bookingService.updateBookingStatus(
          token: token,
          bookingId: bookingId,
          status: 'parcelReceived',
        );
      } else if (action == 'collected') {
        result = await _bookingService.updateBookingStatus(
          token: token,
          bookingId: bookingId,
          status: 'collected',
        );
      }

      if (mounted) {
        if (result != null && result['success'] == true) {
          String message;
          if (action == 'accept') {
            message = 'Booking accepted! Owner has been notified.';
          } else if (action == 'reject') {
            message = 'Booking rejected';
          } else if (action == 'received') {
            message = '✅ Parcel marked as received! Owner has been notified.';
          } else if (action == 'collected') {
            message = '✅ Handover complete! Transaction finished.';
          } else {
            message = 'Booking updated';
          }
          
          showSuccessSnackBar(context, message);
          _loadReceiverRequests(); // Reload the list
        } else {
          final errorMsg = result?['message'] ?? 'Failed to update booking';
          showErrorSnackBar(context, errorMsg);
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

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.blue;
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
      case 'completed':
        return Icons.done_all;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receiver Requests'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReceiverRequests,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _receiverRequests.isEmpty) {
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
              onPressed: _loadReceiverRequests,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_receiverRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No receiver requests',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'When someone books you as a receiver,\nyou\'ll see their requests here',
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
      onRefresh: _loadReceiverRequests,
      child: LoadingOverlay(
        isLoading: _isLoading,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _receiverRequests.length,
          itemBuilder: (context, index) {
            final booking = _receiverRequests[index];
            return _buildBookingCard(booking);
          },
        ),
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final status = booking['status'] as String?;
    final isPending = status?.toLowerCase() == 'pending';
    final isConfirmed = status?.toLowerCase() == 'confirmed';
    final isParcelReceived = status?.toLowerCase() == 'parcelreceived';
    final isCollected = status?.toLowerCase() == 'collected';
    final ownerId = booking['ownerId'];
    final ownerName = booking['ownerName'] ?? 'Unknown User';
    final ownerEmail = booking['ownerEmail'];
    final ownerPhone = booking['ownerPhone'];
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
            // Header with requester name and status
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Request from $ownerName',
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
            const Divider(height: 24),

            // Owner contact info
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
                    backgroundColor: Colors.blue.shade100,
                    radius: 24,
                    child: Text(
                      ownerName[0].toUpperCase(),
                      style: TextStyle(
                        color: Colors.blue.shade700,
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
                          ownerName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (ownerEmail != null) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.email, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  ownerEmail,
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
                        if (ownerPhone != null) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.phone, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                ownerPhone,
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
              label: 'Parcel',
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

            // Action buttons for pending requests
            if (isPending) ...[
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final id = _getBookingId(booking);
                        if (id != null) _showRejectConfirmation(id);
                      },
                      icon: const Icon(Icons.close, color: Colors.red),
                      label: const Text(
                        'Reject',
                        style: TextStyle(color: Colors.red),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final id = _getBookingId(booking);
                        if (id != null) _showAcceptConfirmation(id);
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('Accept'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            // Mark as Received button for confirmed bookings
            if (isConfirmed) ...[
              const Divider(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Waiting for parcel delivery from courier',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final id = _getBookingId(booking);
                    if (id != null) _showMarkReceivedConfirmation(id, parcelDescription);
                  },
                  icon: const Icon(Icons.inventory_2),
                  label: const Text('Mark as Received'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],

            // Waiting for owner to collect - parcel received
            if (isParcelReceived) ...[
              const Divider(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.schedule, color: Colors.orange.shade700, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Ready for Handover',
                            style: TextStyle(
                              color: Colors.orange.shade900,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You have the parcel. Mark as handed over when owner collects.',
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final id = _getBookingId(booking);
                    if (id != null && ownerId != null) {
                      _showHandoverCompleteDialog(
                        bookingId: id,
                        ownerId: ownerId is int ? ownerId : int.tryParse(ownerId.toString()) ?? 0,
                        ownerName: ownerName,
                        parcelDescription: parcelDescription,
                      );
                    }
                  },
                  icon: const Icon(Icons.handshake),
                  label: const Text('Mark as Handed Over'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],

            // Completed - parcel collected
            if (isCollected) ...[
              const Divider(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade50, Colors.teal.shade50],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.celebration, color: Colors.green.shade700, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Delivery Completed!',
                            style: TextStyle(
                              color: Colors.green.shade900,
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
                      'Owner has collected the parcel. Great job! 🎉',
                      style: TextStyle(
                        color: Colors.green.shade700,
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

  void _showAcceptConfirmation(int bookingId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accept Booking'),
        content: const Text(
          'Are you sure you want to accept this booking request?\n\n'
          'You will be responsible for receiving and holding this parcel until the owner collects it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleBookingAction(bookingId, 'accept');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }

  void _showRejectConfirmation(int bookingId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Booking'),
        content: const Text(
          'Are you sure you want to reject this booking request?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleBookingAction(bookingId, 'reject');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _showMarkReceivedConfirmation(int bookingId, String parcelDescription) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Parcel Received'),
        content: Text(
          'Confirm that you have received the parcel from the delivery service?\n\n'
          'Parcel: $parcelDescription\n\n'
          'The owner will be notified and can now collect it from you.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleBookingAction(bookingId, 'received');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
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

  void _showHandoverCompleteDialog({
    required int bookingId,
    required int ownerId,
    required String ownerName,
    required String parcelDescription,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => HandoverCompleteDialog(
        bookingId: bookingId,
        ownerId: ownerId,
        ownerName: ownerName,
        parcelDescription: parcelDescription,
        onCompleted: () async {
          // Mark as collected after rating is submitted
          await _handleBookingAction(bookingId, 'collected');
        },
      ),
    );
  }
}
