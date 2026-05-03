import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../admin/event_details_screen.dart';
// Is import ko check karlein ke aapki create_event_screen kahan hai
import '../admin/create_event_screen.dart'; 

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'all';
  int _debugTapCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EventProvider>(context, listen: false).loadAllEvents();
    });
  }

  /// Method to create test events with different statuses
  Future<void> _createTestEvents() async {
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUserId;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User ID not found')),
      );
      return;
    }

    try {
      // Create multiple test events with different statuses
      final testEvents = [
        {
          'eventName': 'Wedding Reception - PLANNED',
          'status': 'planned',
          'location': 'Grand Ballroom, Lahore',
        },
        {
          'eventName': 'Birthday Party - ONGOING',
          'status': 'ongoing',
          'location': 'Home, Karachi',
        },
        {
          'eventName': 'Corporate Meeting - COMPLETED',
          'status': 'completed',
          'location': 'Office Building, Islamabad',
        },
        {
          'eventName': 'Music Festival - PLANNED',
          'status': 'planned',
          'location': 'City Park, Multan',
        },
        {
          'eventName': 'Graduation Ceremony - ONGOING',
          'status': 'ongoing',
          'location': 'University, Peshawar',
        },
        {
          'eventName': 'Conference - COMPLETED',
          'status': 'completed',
          'location': 'Hotel, Quetta',
        },
      ];

      for (final event in testEvents) {
        await eventProvider.createEventWithStatus(
          userId: userId,
          eventName: event['eventName'] as String,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 7)),
          location: event['location'] as String,
          status: event['status'] as String,
        );
      }

      await eventProvider.loadAllEvents();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Test events created! Now try filtering by Ongoing & Completed')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getEventImageUrl(EventModel event) {
    if (event.imageUrl != null && event.imageUrl!.isNotEmpty) {
      return event.imageUrl!;
    }

    final title = event.eventName.toLowerCase();
    if (title.contains('sport') || title.contains('gala')) {
      return 'assets/images/sportgala.jpg';
    }
    if (title.contains('birthday') || title.contains('party')) {
      return 'assets/images/birthday_party.jpg';
    }
    if (title.contains('workshop') || title.contains('live')) {
      return 'assets/images/digital-environment-scene.jpg';
    }
    if (title.contains('coding') || title.contains('seminar') || title.contains('annual')) {
      return 'assets/images/workshop.jpg';
    }
    return 'assets/images/digital-environment-scene.jpg';
  }

  Widget _buildEventImage(String imageUrl, ThemeData theme) {
    if (imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(color: theme.colorScheme.primary),
      );
    }

    return Image.asset(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(color: theme.colorScheme.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = Provider.of<EventProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final theme = Theme.of(context);

    final filteredEvents = eventProvider.userEvents.where((e) {
      final search = _searchController.text.trim().toLowerCase();
      final statusMatch = _selectedStatus == 'all' || (e.status.toLowerCase() == _selectedStatus);
      final queryMatch = search.isEmpty || 
          e.eventName.toLowerCase().contains(search) || 
          (e.location?.toLowerCase().contains(search) ?? false);
      
      // Debug print
      if (_selectedStatus == 'ongoing') {
        debugPrint('Event: ${e.eventName}, Status: ${e.status}, Match: $statusMatch');
      }
      
      return statusMatch && queryMatch;
    }).toList();

    return Scaffold(
      // --- FIXED: Added Floating Action Button to create events ---
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateEventScreen()),
          ).then((_) {
            // Event create karne ke baad list ko refresh karne ke liye
            eventProvider.loadAllEvents();
          });
        },
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: GestureDetector(
                onTap: () {
                  // Easter egg: Tap 3 times to show test data button
                  _debugTapCount++;
                  if (_debugTapCount == 3) {
                    _debugTapCount = 0;
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Debug: Create Test Events'),
                        content: const Text('Generate test events with different statuses (Planned, Ongoing, Completed)?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _createTestEvents();
                            },
                            child: const Text('Create'),
                          ),
                        ],
                      ),
                    );
                  }
                },
                child: const Text('Discover Events', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Icon(Icons.event_available, size: 80, color: Colors.white.withOpacity(0.2)),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () async {
                  await authProvider.signOut();
                  if (mounted) Navigator.pushReplacementNamed(context, '/login');
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search events...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['all', 'planned', 'ongoing', 'completed'].map((s) {
                        final isSelected = _selectedStatus == s;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(s.toUpperCase()),
                            selected: isSelected,
                            onSelected: (_) => setState(() => _selectedStatus = s),
                            selectedColor: theme.colorScheme.primary,
                            labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          eventProvider.isLoading
              ? const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              : filteredEvents.isEmpty
                  ? SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            const Text('No events found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                            const SizedBox(height: 24),
                            // Debug info
                            Text(
                              'Total events: ${eventProvider.userEvents.length}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              'Filter: $_selectedStatus',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            if (eventProvider.userEvents.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: Column(
                                  children: [
                                    Text(
                                      'Available statuses: ${eventProvider.userEvents.map((e) => e.status).toSet().join(", ")}',
                                      style: const TextStyle(fontSize: 11, color: Colors.orange),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: () => eventProvider.loadAllEvents(),
                                      child: const Text('🔄 Refresh'),
                                    ),
                                  ],
                                ),
                              ),
                            // Show button if no events at all
                            if (eventProvider.userEvents.isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 24),
                                child: ElevatedButton.icon(
                                  onPressed: _createTestEvents,
                                  icon: const Icon(Icons.add_circle),
                                  label: const Text('Generate Test Events'),
                                ),
                              ),
                          ],
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildEventCard(context, filteredEvents[index]),
                          childCount: filteredEvents.length,
                        ),
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, EventModel event) {
    final theme = Theme.of(context);
    final imageUrl = _getEventImageUrl(event);
    final status = event.status.toLowerCase();
    final bool isPlanned = status == 'planned';
    final bool isOngoing = status == 'ongoing';
    final bool isCompleted = status == 'completed';
    final bool isCancelled = status == 'cancelled';
    final buttonText = isPlanned ? 'START EVENT' : isOngoing ? 'ONGOING' : isCompleted ? 'COMPLETED' : 'CANCELLED';
    final buttonEnabled = isPlanned;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailsScreen(event: event)));
        },
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Network Image Placeholder
                    _buildEventImage(imageUrl, theme),
                    // Gradient Overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          children: [
                            Text(DateFormat('MMM').format(event.startDate), style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                            Text(DateFormat('dd').format(event.startDate), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.eventName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(event.location ?? 'TBD', style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonEnabled ? theme.colorScheme.primary : Colors.grey.shade400,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: buttonEnabled
                          ? () async {
                              final authProvider = Provider.of<AuthProvider>(context, listen: false);
                              final eventProvider = Provider.of<EventProvider>(context, listen: false);
                              if (authProvider.currentUserId == null) return;

                              final success = await eventProvider.updateEvent(
                                eventId: event.id,
                                status: 'ongoing',
                                userId: authProvider.currentUserId!,
                              );
                              if (success) {
                                await eventProvider.loadAllEvents();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Event status updated to ongoing')),
                                  );
                                }
                              } else {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(eventProvider.errorMessage ?? 'Unable to update event status')),
                                  );
                                }
                              }
                            }
                          : null,
                      child: Text(buttonText),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}