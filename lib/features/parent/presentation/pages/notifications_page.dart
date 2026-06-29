import 'package:flutter/material.dart';

import '../../data/services/parent_notification_service.dart';
import '../parent_theme.dart';

class ParentNotificationsPage extends StatefulWidget {
  const ParentNotificationsPage({super.key});

  @override
  State<ParentNotificationsPage> createState() =>
      _ParentNotificationsPageState();
}

class _ParentNotificationsPageState extends State<ParentNotificationsPage> {
  final _service = ParentNotificationService();
  late Future<List<ParentNotification>> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = _service.fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ParentTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            ParentTopBar(
              title: 'Notifications',
              subtitle: 'Placement alerts and updates',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: FutureBuilder<List<ParentNotification>>(
                future: _notifications,
                builder: (context, snapshot) {
                  final items = snapshot.data ?? const [];
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (items.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: const [
                        ParentInfoCard(
                          icon: Icons.notifications_rounded,
                          title: 'Placement Alerts',
                          subtitle: 'No placement updates yet',
                          color: ParentTheme.blue,
                          tint: ParentTheme.tintBlue,
                        ),
                      ],
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      final refreshed = _service.fetchNotifications();
                      setState(() => _notifications = refreshed);
                      await refreshed;
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final high = item.priority.toLowerCase() == 'high';
                        return ParentInfoCard(
                          icon: high
                              ? Icons.notification_important_rounded
                              : Icons.notifications_rounded,
                          title: item.title,
                          subtitle: item.message,
                          color: high ? ParentTheme.red : ParentTheme.purple,
                          tint: high
                              ? ParentTheme.tintRed
                              : ParentTheme.tintPurple,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
