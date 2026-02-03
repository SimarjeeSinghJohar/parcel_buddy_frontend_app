import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:parcel_buddy_frontend_app/screens/create_request_screen.dart';
import 'package:parcel_buddy_frontend_app/screens/ratings_screen.dart';
import 'package:parcel_buddy_frontend_app/screens/set_availability_screen.dart';
import 'package:parcel_buddy_frontend_app/screens/browse_receivers_screen.dart';
import 'package:parcel_buddy_frontend_app/screens/notifications_screen.dart';
import 'package:parcel_buddy_frontend_app/screens/my_booking_requests_screen.dart';
import 'package:parcel_buddy_frontend_app/providers/auth_provider.dart';
import 'package:parcel_buddy_frontend_app/services/booking_service.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _rating = 0;
  int _pendingRequestsCount = 0;
  int _ownerBookingsCount = 0;
  final BookingService _bookingService = BookingService();

  @override
  void initState() {
    super.initState();
    _loadPendingRequestsCount();
    _loadOwnerBookingsCount();
  }

  Future<void> _loadPendingRequestsCount() async {
    final authProvider = context.read<AuthProvider>();
    final token = authProvider.user?.token;
    
    if (token == null) return;
    
    try {
      final bookings = await _bookingService.getBookings(
        token: token,
        role: 'receiver',
      );
      
      final pendingCount = bookings.where((b) => b['status']?.toLowerCase() == 'pending').length;
      
      if (mounted) {
        setState(() {
          _pendingRequestsCount = pendingCount;
        });
      }
    } catch (e) {
      // Silently fail for count updates
    }
  }

  Future<void> _loadOwnerBookingsCount() async {
    final authProvider = context.read<AuthProvider>();
    final token = authProvider.user?.token;
    
    if (token == null) return;
    
    try {
      final bookings = await _bookingService.getBookings(
        token: token,
        role: 'owner',
      );
      
      // Count confirmed and received bookings (important status updates for owner)
      final importantCount = bookings.where((b) => 
        b['status']?.toLowerCase() == 'confirmed' || 
        b['status']?.toLowerCase() == 'parcelreceived'
      ).length;
      
      if (mounted) {
        setState(() {
          _ownerBookingsCount = importantCount;
        });
      }
    } catch (e) {
      // Silently fail for count updates
    }
  }

  Widget buildStar(int index) {
    return IconButton(
      icon: Icon(
        index < _rating ? Icons.star : Icons.star_border,
        color: Colors.amber,
        size: 32,
      ),
      onPressed: () {
        setState(() {
          _rating = index + 1;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parcel Buddy'),
        actions: [
          // Notification icon with badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                tooltip: 'Notifications',
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationsScreen(),
                    ),
                  );
                  // Reload count when returning from notifications
                  if (result == true || result == null) {
                    _loadPendingRequestsCount();
                  }
                },
              ),
              if (_pendingRequestsCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      _pendingRequestsCount > 9 ? '9+' : '$_pendingRequestsCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await authProvider.logout();
              // Force navigation to login screen
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(
                      Icons.account_circle,
                      size: 60,
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Welcome, ${user?.name ?? 'User'}!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    if (user?.address != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_on, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              user?.city ?? '',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    
                    // Verification badges
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (user?.emailVerified == true) ...[
                          const Icon(Icons.verified, size: 16, color: Colors.green),
                          const SizedBox(width: 4),
                          const Text(
                            'Email Verified',
                            style: TextStyle(fontSize: 12, color: Colors.green),
                          ),
                          const SizedBox(width: 12),
                        ],
                        if (user?.phoneVerified == true) ...[
                          const Icon(Icons.phone_in_talk, size: 16, color: Colors.green),
                          const SizedBox(width: 4),
                          const Text(
                            'Phone Verified',
                            style: TextStyle(fontSize: 12, color: Colors.green),
                          ),
                        ],
                        if (user?.emailVerified == false || user?.phoneVerified == false) ...[
                          const Icon(Icons.warning_amber, size: 16, color: Colors.orange),
                          const SizedBox(width: 4),
                          const Text(
                            'Verification Pending',
                            style: TextStyle(fontSize: 12, color: Colors.orange),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _ActionCard(
              icon: Icons.calendar_today,
              title: 'Set Your Availability',
              subtitle: user?.isVerified == true 
                  ? 'Receive parcels for others'
                  : '⚠️ Requires verification',
              color: user?.isVerified == true ? Colors.green : Colors.grey,
              onTap: () async {
                if (user?.isVerified == true) {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SetAvailabilityScreen(),
                    ),
                  );
                  if (result == true) {
                    _loadPendingRequestsCount(); // Reload in case there are new bookings
                  }
                } else {
                  _showVerificationRequiredDialog(context);
                }
              },
            ),
            const SizedBox(height: 12),
            // Receiver Requests Card with badge
            _ActionCardWithBadge(
              icon: Icons.inbox,
              title: 'Receiver Requests',
              subtitle: _pendingRequestsCount > 0
                  ? '$_pendingRequestsCount pending request${_pendingRequestsCount > 1 ? 's' : ''}'
                  : 'View your receiver requests',
              color: _pendingRequestsCount > 0 ? Colors.orange : Colors.purple,
              badgeCount: _pendingRequestsCount,
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsScreen(),
                  ),
                );
                // Reload count when returning
                if (result == true || result == null) {
                  _loadPendingRequestsCount();
                }
              },
            ),
            const SizedBox(height: 12),
            // My Booking Requests Card with badge
            _ActionCardWithBadge(
              icon: Icons.send,
              title: 'My Booking Requests',
              subtitle: _ownerBookingsCount > 0
                  ? '$_ownerBookingsCount status update${_ownerBookingsCount > 1 ? 's' : ''}'
                  : 'Track your booking status',
              color: _ownerBookingsCount > 0 ? Colors.teal : Colors.indigo,
              badgeCount: _ownerBookingsCount,
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyBookingRequestsScreen(),
                  ),
                );
                // Reload count when returning
                if (result == true || result == null) {
                  _loadOwnerBookingsCount();
                }
              },
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.search,
              title: 'Find a Receiver',
              subtitle: 'Book someone to hold your parcel',
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BrowseReceiversScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.add_box,
              title: 'Create Delivery Request',
              subtitle: 'Send a new parcel',
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CreateRequestScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.star,
              title: 'Rate a User',
              subtitle: 'Share your experience',
              color: Colors.amber,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RatingScreen(
                      raterId: '1',
                      ratedUserId: '2',
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Rate Your Experience:',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) => buildStar(index)),
            ),
            const SizedBox(height: 8),
            Text(
              _rating > 0
                  ? 'You rated: $_rating star${_rating > 1 ? 's' : ''}'
                  : 'No rating yet',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  
  void _showVerificationRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber, color: Colors.orange, size: 48),
        title: const Text('Verification Required'),
        content: const Text(
          'To receive parcels for others, you must verify your email and phone number. This helps maintain trust and safety in our community.\n\nWould you like to verify now?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(
                context,
                '/email_verification',
                arguments: Provider.of<AuthProvider>(context, listen: false).user?.email ?? '',
              );
            },
            child: const Text('Verify Now'),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCardWithBadge extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final int badgeCount;
  final VoidCallback onTap;

  const _ActionCardWithBadge({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 32),
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        child: Text(
                          badgeCount > 9 ? '9+' : '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: badgeCount > 0 ? Colors.orange : null,
                        fontWeight: badgeCount > 0 ? FontWeight.w500 : null,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
