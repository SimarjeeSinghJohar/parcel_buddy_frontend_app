import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/receiver_profile.dart';
import '../widgets/common_widgets.dart';
import '../services/availability_service.dart';
import '../providers/auth_provider.dart';
import 'receiver_detail_screen.dart';

class BrowseReceiversScreen extends StatefulWidget {
  const BrowseReceiversScreen({super.key});

  @override
  State<BrowseReceiversScreen> createState() => _BrowseReceiversScreenState();
}

class _BrowseReceiversScreenState extends State<BrowseReceiversScreen> {
  bool _isLoading = false;
  final List<ReceiverProfile> _receivers = [];
  final _availabilityService = AvailabilityService();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadReceivers();
  }

  Future<void> _loadReceivers() async {
    setState(() => _isLoading = true);
    
    try {
      // Get user's location from auth provider
      final authProvider = context.read<AuthProvider>();
      final userLat = authProvider.user?.latitude ?? 43.6532;
      final userLng = authProvider.user?.longitude ?? -79.3832;
      
      // Fetch available slots from /api/availability endpoint
      final availableSlots = await _availabilityService.getAvailableSlots();
      
      _receivers.clear();
      
      // Convert availability slots to receiver profiles
      for (final slot in availableSlots) {
        final name = slot['name'] ?? slot['user']?['name'] ?? 'Unknown';
        
        _receivers.add(ReceiverProfile(
          userId: slot['userId'].toString(),
          name: name,
          email: slot['user']?['email'] ?? '',
          averageRating: _parseDouble(slot['user']?['averageRating']) ?? 0.0,
          totalParcelsReceived: slot['user']?['totalParcelsReceived'] ?? 0,
          address: slot['address'] ?? 'Address not available',
          latitude: _parseDouble(slot['latitude']) ?? 0.0,
          longitude: _parseDouble(slot['longitude']) ?? 0.0,
          distanceKm: _calculateDistance(
            userLat, 
            userLng, 
            _parseDouble(slot['latitude']) ?? 0.0,
            _parseDouble(slot['longitude']) ?? 0.0,
          ),
          availabilityId: slot['id'], // This is the slot ID needed for booking
          availableDates: [
            '${_formatDateTime(slot['startTime'])} - ${_formatDateTime(slot['endTime'])}'
          ],
        ));
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(context, 'Failed to load receivers');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
  
  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    // Simple Haversine formula for calculating distance
    const double earthRadiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);
    final a = 
      sin(dLat / 2) * sin(dLat / 2) +
      cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
      sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * asin(sqrt(a));
    return earthRadiusKm * c;
  }
  
  double _toRadians(double degrees) {
    return degrees * pi / 180.0;
  }
  
  String _formatDateTime(dynamic dateTime) {
    if (dateTime == null) return '';
    try {
      final dt = DateTime.parse(dateTime.toString());
      return '${dt.month}/${dt.day} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredReceivers = _receivers.where((r) =>
      r.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      r.address.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Parcel Receivers'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name or location...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          
          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Near Me'),
                  selected: false,
                  onSelected: (selected) {
                    // TODO: Implement filter
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Available Today'),
                  selected: false,
                  onSelected: (selected) {
                    // TODO: Implement filter
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Highly Rated'),
                  selected: false,
                  onSelected: (selected) {
                    // TODO: Implement filter
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Results
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredReceivers.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No receivers found', style: TextStyle(fontSize: 18)),
                            SizedBox(height: 8),
                            Text('Try adjusting your search or filters'),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadReceivers,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredReceivers.length,
                          itemBuilder: (context, index) {
                            return _ReceiverCard(
                              receiver: filteredReceivers[index],
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ReceiverDetailScreen(
                                      receiver: filteredReceivers[index],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _ReceiverCard extends StatelessWidget {
  final ReceiverProfile receiver;
  final VoidCallback onTap;

  const _ReceiverCard({
    required this.receiver,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.blue.shade100,
                    child: Text(
                      receiver.name[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          receiver.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 16, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              '${receiver.averageRating.toStringAsFixed(1)} (${receiver.totalParcelsReceived} parcels)',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (receiver.distanceKm != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${receiver.distanceKm!.toStringAsFixed(1)} km',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      receiver.address,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
              if (receiver.availableDates.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        receiver.availableDates.first,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
