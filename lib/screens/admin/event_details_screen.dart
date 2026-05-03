import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../providers/ai_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import 'edit_event_screen.dart';

class EventDetailsScreen extends StatelessWidget {
  final EventModel event;

  const EventDetailsScreen({super.key, required this.event});

  Widget _buildEventImageBackground(BuildContext context, EventModel event) {
    if (event.imageUrl != null && event.imageUrl!.startsWith('http')) {
      return Image.network(
        event.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultBackground(context);
        },
      );
    }

    final title = event.eventName.toLowerCase();
    final assetPath = (title.contains('sport') || title.contains('gala'))
        ? 'assets/images/sportgala.jpg'
        : 'assets/images/birthday_party.jpg';

    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildDefaultBackground(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildEventImageBackground(context, event),
            ),
            actions: [
              // Only show edit button for admin users who created the event
              if (authProvider.userRole == 'admin' && event.userId == authProvider.currentUserId)
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  onPressed: () {
                    Provider.of<AIProvider>(context, listen: false).clearAll();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EditEventScreen(event: event)),
                    );
                  },
                ),
              // Only show delete button for admin users who created the event
              if (authProvider.userRole == 'admin' && event.userId == authProvider.currentUserId)
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  onPressed: () => _showDeleteDialog(context, authProvider, eventProvider),
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          event.eventName,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _buildStatusBadge(event.status),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildInfoRow(context, Icons.calendar_today, 'Date', 
                    '${DateFormat('MMM dd').format(event.startDate)} - ${DateFormat('MMM dd, yyyy').format(event.endDate)}'),
                  _buildInfoRow(context, Icons.location_on, 'Location', event.location ?? 'TBD'),
                  _buildInfoRow(context, Icons.payments, 'Budget', '\$${event.budget?.toStringAsFixed(2) ?? 'N/A'}'),
                  _buildInfoRow(context, Icons.people, 'Expected Guests', '${event.estimatedGuests ?? 'N/A'} Guests'),
                  
                  const SizedBox(height: 32),
                  Text(
                    'About this Event',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    event.eventDescription ?? 'No description provided.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  
                  // Show AI Assistant only for admin users
                  if (authProvider.userRole == 'admin') ...[
                    const SizedBox(height: 40),
                    const Divider(),
                    const SizedBox(height: 24),
                    
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: theme.colorScheme.secondary),
                        const SizedBox(width: 8),
                        Text(
                          'AI Event Assistant',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Use Gemini AI to help plan your event logistics.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),

                    _buildAIFeatureCard(
                      context: context,
                      title: 'Planning Suggestions',
                      description: 'Get AI-powered advice on budget allocation and logistics.',
                      icon: Icons.lightbulb_outline,
                      buttonText: 'Generate Suggestions',
                      contentGetter: (p) => p.generatedSuggestions,
                      onGenerate: (p) => p.generateEventSuggestions(
                        eventName: event.eventName,
                        estimatedGuests: event.estimatedGuests ?? 50,
                        budget: event.budget,
                        venue: event.location,
                        eventType: event.eventType ?? 'general',
                      ),
                    ),
                    
                    const SizedBox(height: 16),

                    _buildAIFeatureCard(
                      context: context,
                      title: 'Reminders & Summary',
                      description: 'Generate a checklist of reminders for before and during the event.',
                      icon: Icons.checklist_rtl,
                      buttonText: 'Generate Reminders',
                      contentGetter: (p) => p.generatedSummary,
                      onGenerate: (p) => p.generateEventSummary(
                        eventName: event.eventName,
                        startDate: event.startDate,
                        endDate: event.endDate,
                        eventDescription: event.eventDescription,
                        estimatedGuests: event.estimatedGuests,
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
      // Show Join Event button for regular users
      bottomNavigationBar: authProvider.userRole != 'admin'
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✅ You have joined this event!'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Join Event'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'planned': color = Colors.blue; break;
      case 'ongoing': color = Colors.orange; break;
      case 'completed': color = Colors.green; break;
      case 'cancelled': color = Colors.red; break;
      default: color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _buildDefaultBackground(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.tertiary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.celebration,
          size: 80,
          color: Colors.white.withOpacity(0.5),
        ),
      ),
    );
  }

  Widget _buildAIFeatureCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required String buttonText,
    required String? Function(AIProvider) contentGetter,
    required Future<void> Function(AIProvider) onGenerate,
  }) {
    final theme = Theme.of(context);
    return Consumer<AIProvider>(
      builder: (context, aiProvider, _) {
        final content = contentGetter(aiProvider);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: theme.colorScheme.secondary),
                    const SizedBox(width: 12),
                    Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(description, style: theme.textTheme.bodyMedium),
                if (content != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.colorScheme.secondary.withOpacity(0.1)),
                    ),
                    child: Text(content, style: const TextStyle(height: 1.5)),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: aiProvider.isLoading ? null : () => onGenerate(aiProvider),
                    icon: aiProvider.isLoading 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.auto_awesome, size: 18),
                    label: Text(aiProvider.isLoading ? 'Thinking...' : buttonText),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context, AuthProvider auth, EventProvider eventProv) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text('Are you sure? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await eventProv.deleteEvent(eventId: event.id, userId: auth.currentUserId!);
              if (success && context.mounted) Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
