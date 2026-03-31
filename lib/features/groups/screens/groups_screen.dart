import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/smart_list.dart';
import '../../../core/widgets/animated_fab.dart';
import '../../groups/providers/groups_provider.dart';
import '../../../core/models/group.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GroupsProvider>().loadMyGroups();
      context.read<GroupsProvider>().loadDiscoverGroups();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Groups'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'My Groups'),
            Tab(text: 'Discover'),
          ],
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MyGroupsTab(),
          _DiscoverGroupsTab(),
        ],
      ),
      floatingActionButton: AnimatedFAB(
        icon: Icons.add,
        tooltip: 'Create Group',
        onPressed: () {
          // TODO: Implement create group
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Create group feature coming soon!')),
          );
        },
      ),
    );
  }
}

class _MyGroupsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final groupsProvider = context.watch<GroupsProvider>();

    return SmartList<Group>(
      isLoading: groupsProvider.isLoading,
      errorMessage: groupsProvider.errorMessage,
      items: groupsProvider.myGroups,
      emptyMessage: 'No groups yet\nCreate or join a group to start collaborating',
      emptyIcon: Icons.groups_outlined,
      onRefresh: () => context.read<GroupsProvider>().loadMyGroups(),
      itemBuilder: (context, group) {
        return HeroCard(
          title: group.name,
          subtitle: '${group.members.length} members • ${group.subject}',
          icon: Icon(
            _getGroupIcon(group.type),
            color: _getGroupColor(group.health.activityLevel),
          ),
          statusColor: _getGroupColor(group.health.activityLevel),
          progress: group.progress,
          trailing: Icon(
            Icons.chevron_right,
            color: ThinkHubTokens.textSecondary,
          ),
          onTap: () {
            context.push('/groups/${group.id}');
          },
        );
      },
    );
  }
  
  IconData _getGroupIcon(GroupType type) {
    switch (type) {
      case GroupType.study:
        return Icons.menu_book;
      case GroupType.project:
        return Icons.work_outline;
      case GroupType.research:
        return Icons.science_outlined;
      case GroupType.brainstorming:
        return Icons.lightbulb_outline;
    }
  }
  
  Color _getGroupColor(HealthStatus status) {
    switch (status) {
      case HealthStatus.healthy:
        return ThinkHubTokens.success;
      case HealthStatus.warning:
        return ThinkHubTokens.warning;
      case HealthStatus.critical:
        return ThinkHubTokens.error;
    }
  }
}

class _DiscoverGroupsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final groupsProvider = context.watch<GroupsProvider>();

    return SmartList<Group>(
      isLoading: groupsProvider.isLoading,
      errorMessage: groupsProvider.errorMessage,
      items: groupsProvider.discoverGroups,
      emptyMessage: 'No groups to discover\nCheck back later for new opportunities',
      emptyIcon: Icons.explore_outlined,
      onRefresh: () => context.read<GroupsProvider>().loadDiscoverGroups(),
      itemBuilder: (context, group) {
        return HeroCard(
          title: group.name,
          subtitle: '${group.members.length} members • ${group.subject}',
          icon: Icon(
            _getGroupIcon(group.type),
            color: ThinkHubTokens.primary,
          ),
          statusColor: ThinkHubTokens.primary,
          trailing: ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Joining ${group.name}...')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ThinkHubTokens.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Join'),
          ),
          onTap: () {
            // TODO: Show group details
          },
        );
      },
    );
  }
  
  IconData _getGroupIcon(GroupType type) {
    switch (type) {
      case GroupType.study:
        return Icons.menu_book;
      case GroupType.project:
        return Icons.work_outline;
      case GroupType.research:
        return Icons.science_outlined;
      case GroupType.brainstorming:
        return Icons.lightbulb_outline;
    }
  }
}

