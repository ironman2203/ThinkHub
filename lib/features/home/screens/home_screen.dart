import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/models/task.dart';
import '../../../core/models/group.dart';
import '../../auth/providers/auth_provider.dart';
import '../../groups/providers/groups_provider.dart';
import '../../tasks/providers/tasks_provider.dart';
import '../../meetups/providers/meetups_provider.dart';
import '../../ai/providers/ai_provider.dart';
import '../widgets/active_group_card.dart';
import '../widgets/agenda_item.dart';
import '../widgets/ai_nudge_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _aiGreeting;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final groupsProvider = context.read<GroupsProvider>();
    final tasksProvider = context.read<TasksProvider>();
    final meetupsProvider = context.read<MeetupsProvider>();
    final aiProvider = context.read<AIProvider>();
    final authProvider = context.read<AuthProvider>();

    await Future.wait([
      groupsProvider.loadMyGroups(),
      meetupsProvider.loadMeetups(),
      if (authProvider.currentUser != null)
        aiProvider.loadInsights(authProvider.currentUser!.id),
    ]);

    // Generate AI greeting
    if (authProvider.currentUser != null) {
      _generateAIGreeting(
        authProvider.currentUser!.name,
        groupsProvider,
        tasksProvider,
        meetupsProvider,
        aiProvider,
      );
    }
  }

  Future<void> _generateAIGreeting(
    String userName,
    GroupsProvider groupsProvider,
    TasksProvider tasksProvider,
    MeetupsProvider meetupsProvider,
    AIProvider aiProvider,
  ) async {
    final myGroups = groupsProvider.myGroups;

    final tasksDue = myGroups.fold<int>(
      0,
      (sum, group) =>
          sum +
          tasksProvider
              .getTasksByGroup(group.id)
              .where((t) => t.isDueSoon)
              .length,
    );

    final meetupsTomorrow = meetupsProvider.upcomingMeetups.where((m) {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      return m.dateTime.year == tomorrow.year &&
          m.dateTime.month == tomorrow.month &&
          m.dateTime.day == tomorrow.day;
    }).length;

    final inactiveGroups = myGroups
        .where((g) =>
            g.health.activityLevel == HealthStatus.warning ||
            g.health.activityLevel == HealthStatus.critical)
        .length;

    final greeting = await aiProvider.generateSmartGreeting(
      userName: userName,
      tasksDue: tasksDue,
      meetupsTomorrow: meetupsTomorrow,
      inactiveGroups: inactiveGroups,
    );

    if (mounted) {
      setState(() {
        _aiGreeting = greeting;
      });
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final groupsProvider = context.watch<GroupsProvider>();
    final tasksProvider = context.watch<TasksProvider>();
    final meetupsProvider = context.watch<MeetupsProvider>();
    final aiProvider = context.watch<AIProvider>();

    final userName = authProvider.currentUser?.name ?? 'User';
    final myGroups = groupsProvider.myGroups;
    final todayMeetups = meetupsProvider.todayMeetups;
    final unreadInsights = aiProvider.unreadInsights;

    // Calculate stats for greeting
    final tasksDue = myGroups.fold<int>(
      0,
      (sum, group) =>
          sum +
          tasksProvider
              .getTasksByGroup(group.id)
              .where((t) => t.isDueSoon)
              .length,
    );
    final meetupsTomorrow = meetupsProvider.upcomingMeetups.where((m) {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      return m.dateTime.year == tomorrow.year &&
          m.dateTime.month == tomorrow.month &&
          m.dateTime.day == tomorrow.day;
    }).length;
    final inactiveGroups = myGroups
        .where((g) =>
            g.health.activityLevel == HealthStatus.warning ||
            g.health.activityLevel == HealthStatus.critical)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ThinkHub'),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined),
                if (unreadInsights.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => context.go('/ai-insights'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Smart Greeting
              _buildSmartGreeting(
                userName,
                tasksDue,
                meetupsTomorrow,
                inactiveGroups,
              ),

              const SizedBox(height: 32),

              // Active Groups Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Active Groups',
                    style: AppTextStyles.h4,
                  ),
                  TextButton(
                    onPressed: () => context.go('/groups'),
                    child: const Text('See All'),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (myGroups.isEmpty)
                _buildEmptyState(
                  'No groups yet',
                  'Join or create a group to start collaborating',
                  Icons.groups_outlined,
                )
              else
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: myGroups.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      return ActiveGroupCard(
                        group: myGroups[index],
                        onTap: () => context.go('/group/${myGroups[index].id}'),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 32),

              // Today's Agenda
              const Text(
                "Today's Agenda",
                style: AppTextStyles.h4,
              ),

              const SizedBox(height: 16),

              if (tasksDue == 0 && todayMeetups.isEmpty)
                _buildEmptyState(
                  'All clear!',
                  'No tasks or meetups scheduled for today',
                  Icons.check_circle_outline,
                )
              else
                Column(
                  children: [
                    // Tasks due today
                    ...myGroups.expand((group) {
                      final groupTasks = tasksProvider
                          .getTasksByGroup(group.id)
                          .where((t) => t.isDueSoon)
                          .toList();
                      return groupTasks.map((task) => AgendaItem(
                            icon: Icons.check_circle_outline,
                            iconColor: _getPriorityColor(task.priority),
                            title: task.title,
                            subtitle: 'Task • ${group.name}',
                            time: task.dueDate != null
                                ? DateFormat('h:mm a').format(task.dueDate!)
                                : null,
                          ));
                    }),

                    // Meetups today
                    ...todayMeetups.map((meetup) {
                      final group = myGroups.firstWhere(
                        (g) => g.id == meetup.groupId,
                        orElse: () => myGroups.first,
                      );
                      return AgendaItem(
                        icon: Icons.location_on,
                        iconColor: AppColors.info,
                        title: meetup.title,
                        subtitle: 'Meet-up • ${group.name}',
                        time: DateFormat('h:mm a').format(meetup.dateTime),
                      );
                    }),
                  ],
                ),

              const SizedBox(height: 32),

              // AI Nudges
              if (unreadInsights.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'AI Insights',
                      style: AppTextStyles.h4,
                    ),
                    TextButton(
                      onPressed: () => context.go('/ai-insights'),
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...unreadInsights.take(2).map((insight) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AINudgeCard(
                      insight: insight,
                      onTap: () => context.go('/ai-insights'),
                    ),
                  );
                }),
              ],

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSmartGreeting(
    String userName,
    int tasksDue,
    int meetupsTomorrow,
    int inactiveGroups,
  ) {
    final stats = <String>[];
    if (tasksDue > 0) stats.add('$tasksDue task${tasksDue > 1 ? 's' : ''} due');
    if (meetupsTomorrow > 0)
      stats.add(
          '$meetupsTomorrow meetup${meetupsTomorrow > 1 ? 's' : ''} tomorrow');
    if (inactiveGroups > 0)
      stats.add(
          '$inactiveGroups inactive group${inactiveGroups > 1 ? 's' : ''}');

    // Use AI greeting if available, otherwise fallback
    final greeting = _aiGreeting ?? '${_getGreeting()}, $userName 👋';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
          if (stats.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'You have ${stats.join(', ')}.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Text(
              "You're all caught up! Great work.",
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              icon,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.label.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.error;
      case TaskPriority.medium:
        return AppColors.warning;
      case TaskPriority.low:
        return AppColors.success;
    }
  }
}
