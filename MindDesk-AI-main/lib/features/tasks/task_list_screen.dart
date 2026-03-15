/// task_list_screen.dart
/// Displays all user tasks with filtering by status.
/// Users can add, edit, delete, and update task statuses.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../models/task_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';
import 'add_task_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Tab labels for filtering tasks by status
  final List<String> _statusTabs = ['All', 'To Do', 'In Progress', 'Completed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          // Sort/filter action (UI placeholder for project demo)
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondaryLight,
          tabs: _statusTabs
              .map((s) => Tab(text: s))
              .toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _statusTabs.map((status) {
          // Filter tasks based on selected tab
          final filtered = status == 'All'
              ? taskProvider.tasks
              : taskProvider.tasks
                  .where((t) => t.status == status)
                  .toList();

          return _buildTaskList(filtered, theme, taskProvider);
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'task_fab',
        onPressed: () => _navigateToAddTask(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
      ),
    );
  }

  // ─── Task List ────────────────────────────────────────────────────────
  Widget _buildTaskList(
    List<TaskModel> tasks,
    ThemeData theme,
    TaskProvider taskProvider,
  ) {
    if (taskProvider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt_rounded,
              size: 64,
              color: AppColors.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No tasks here!',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to create a new task',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        return _TaskCard(
          task: tasks[index],
          onEdit: () => _navigateToAddTask(context, task: tasks[index]),
          onDelete: () => _deleteTask(context, tasks[index].id),
          onStatusChange: (newStatus) {
            taskProvider.updateTaskStatus(tasks[index].id, newStatus);
          },
        );
      },
    );
  }

  // ─── Navigation ───────────────────────────────────────────────────────
  Future<void> _navigateToAddTask(BuildContext context, {TaskModel? task}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(existingTask: task),
      ),
    );
  }

  // ─── Delete Task ──────────────────────────────────────────────────────
  Future<void> _deleteTask(BuildContext context, String taskId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<TaskProvider>().deleteTask(taskId);
      AppUtils.showSuccessSnackBar(context, 'Task deleted');
    }
  }
}

// ─── Task Card Widget ─────────────────────────────────────────────────────
class _TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final void Function(String) onStatusChange;

  const _TaskCard({
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final priorityColor = AppUtils.getPriorityColor(task.priority);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
        // Left accent border based on priority
        boxShadow: [
          BoxShadow(
            color: priorityColor.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Priority color bar on the left
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: priorityColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row with actions
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              decoration: task.status == 'Completed'
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert_rounded, size: 18),
                          onSelected: (val) {
                            if (val == 'edit') onEdit();
                            if (val == 'delete') onDelete();
                            if (val == 'todo') onStatusChange(AppConstants.statusTodo);
                            if (val == 'inprogress') onStatusChange(AppConstants.statusInProgress);
                            if (val == 'done') onStatusChange(AppConstants.statusCompleted);
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'edit', child: Text('Edit')),
                            const PopupMenuItem(value: 'todo', child: Text('Mark: To Do')),
                            const PopupMenuItem(value: 'inprogress', child: Text('Mark: In Progress')),
                            const PopupMenuItem(value: 'done', child: Text('Mark: Completed')),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete', style: TextStyle(color: AppColors.error)),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Description
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        AppUtils.truncate(task.description, 80),
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Footer: priority chip, status, deadline
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        // Priority chip
                        _buildChip(
                          label: task.priority,
                          color: priorityColor,
                          icon: AppUtils.getPriorityIcon(task.priority),
                        ),

                        // Status chip
                        _buildChip(
                          label: task.status,
                          color: AppUtils.getStatusColor(task.status),
                        ),

                        // Deadline chip
                        if (task.deadline != null)
                          _buildChip(
                            label: AppUtils.daysRemaining(task.deadline!),
                            color: task.isOverdue
                                ? AppColors.error
                                : AppColors.textSecondaryLight,
                            icon: Icons.schedule_rounded,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required Color color,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
