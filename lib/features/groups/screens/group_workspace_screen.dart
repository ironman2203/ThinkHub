import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../groups/providers/groups_provider.dart';
import '../widgets/overview_tab.dart';
import '../widgets/tasks_tab.dart';
import '../widgets/resources_tab.dart';
import '../widgets/chat_tab.dart';
import '../widgets/meetups_tab.dart';
import '../widgets/ai_monitor_tab.dart';

class GroupWorkspaceScreen extends StatefulWidget {
  final String groupId;

  const GroupWorkspaceScreen({super.key, required this.groupId});

  @override
  State<GroupWorkspaceScreen> createState() => _GroupWorkspaceScreenState();
}

class _GroupWorkspaceScreenState extends State<GroupWorkspaceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groupsProvider = context.watch<GroupsProvider>();
    final group = groupsProvider.getGroupById(widget.groupId);

    if (group == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Group not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(group.name),
            Text(
              group.subject,
              style: AppTextStyles.caption,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // TODO: Show group options
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Tasks'),
                Tab(text: 'Resources'),
                Tab(text: 'Chat'),
                Tab(text: 'Meet-Ups'),
                Tab(text: 'AI Monitor'),
              ],
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: AppTextStyles.label,
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          OverviewTab(group: group),
          TasksTab(groupId: widget.groupId),
          ResourcesTab(groupId: widget.groupId),
          ChatTab(groupId: widget.groupId),
          MeetupsTab(groupId: widget.groupId),
          AIMonitorTab(group: group),
        ],
      ),
    );
  }
}
