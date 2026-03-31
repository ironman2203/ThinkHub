import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/models/task.dart';
import '../../tasks/providers/tasks_provider.dart';

class TasksTab extends StatefulWidget {
  final String groupId;

  const TasksTab({super.key, required this.groupId});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TasksProvider>().loadTasks(widget.groupId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasksProvider = context.watch<TasksProvider>();
    
    final todoTasks = tasksProvider.getTasksByStatus(widget.groupId, TaskStatus.todo);
    final inProgressTasks = tasksProvider.getTasksByStatus(widget.groupId, TaskStatus.inProgress);
    final doneTasks = tasksProvider.getTasksByStatus(widget.groupId, TaskStatus.done);

    return Column(
      children: [
        // Add Task Button
        Container(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () {
              // TODO: Add task dialog
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Task'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ),
        
        // Kanban Board
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _KanbanColumn(
                  title: 'To Do',
                  tasks: todoTasks,
                  color: AppColors.error,
                  onTaskTap: (task) => _showTaskDetails(context, task),
                ),
                const SizedBox(width: 16),
                _KanbanColumn(
                  title: 'In Progress',
                  tasks: inProgressTasks,
                  color: AppColors.warning,
                  onTaskTap: (task) => _showTaskDetails(context, task),
                ),
                const SizedBox(width: 16),
                _KanbanColumn(
                  title: 'Done',
                  tasks: doneTasks,
                  color: AppColors.success,
                  onTaskTap: (task) => _showTaskDetails(context, task),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showTaskDetails(BuildContext context, Task task) {
    // TODO: Show task details bottom sheet
  }
}

class _KanbanColumn extends StatelessWidget {
  final String title;
  final List<Task> tasks;
  final Color color;
  final Function(Task) onTaskTap;

  const _KanbanColumn({
    required this.title,
    required this.tasks,
    required this.color,
    required this.onTaskTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: AppTextStyles.label.copyWith(
                    color: color,
                  ),
                ),
                const Spacer(),
                Text(
                  '${tasks.length}',
                  style: AppTextStyles.label.copyWith(
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Tasks
          ...tasks.map((task) {
            return GestureDetector(
              onTap: () => onTaskTap(task),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: AppTextStyles.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (task.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description!,
                        style: AppTextStyles.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (task.assignedToName != null) ...[
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: AppColors.primary.withOpacity(0.1),
                            child: Text(
                              task.assignedToName![0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (task.dueDate != null)
                          Chip(
                            label: Text(
                              '${task.dueDate!.day}/${task.dueDate!.month}',
                              style: const TextStyle(fontSize: 10),
                            ),
                            backgroundColor: task.isOverdue
                                ? AppColors.error.withOpacity(0.1)
                                : AppColors.surface,
                            padding: EdgeInsets.zero,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
