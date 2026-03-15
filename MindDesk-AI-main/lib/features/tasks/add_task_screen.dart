/// add_task_screen.dart
/// Screen for creating a new task or editing an existing one.
/// Supports title, description, priority, deadline, and status fields.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../models/task_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/loading_button.dart';

class AddTaskScreen extends StatefulWidget {
  /// Pass an existing task to edit it; leave null to create a new one
  final TaskModel? existingTask;

  const AddTaskScreen({super.key, this.existingTask});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Task field state
  String _priority = AppConstants.priorityMedium;
  String _status = AppConstants.statusTodo;
  DateTime? _deadline;

  bool _isLoading = false;
  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    // Pre-fill fields when editing an existing task
    if (_isEditing) {
      _titleController.text = widget.existingTask!.title;
      _descriptionController.text = widget.existingTask!.description;
      _priority = widget.existingTask!.priority;
      _status = widget.existingTask!.status;
      _deadline = widget.existingTask!.deadline;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ─── Save Task ────────────────────────────────────────────────────────
  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userId = context.read<AuthProvider>().user!.uid;
    final taskProvider = context.read<TaskProvider>();

    try {
      if (_isEditing) {
        // Update existing task in Firestore
        await taskProvider.updateTask(widget.existingTask!.id, {
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'priority': _priority,
          'status': _status,
          'deadline': _deadline?.millisecondsSinceEpoch,
        });
        if (mounted) AppUtils.showSuccessSnackBar(context, 'Task updated!');
      } else {
        // Create new task in Firestore
        await taskProvider.addTask(
          userId: userId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          deadline: _deadline,
          priority: _priority,
          status: _status,
        );
        if (mounted) AppUtils.showSuccessSnackBar(context, 'Task created!');
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        AppUtils.showErrorSnackBar(context, 'Failed to save task');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── Date Picker ──────────────────────────────────────────────────────
  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _deadline = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : 'New Task'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Task'),
                    content: const Text('Delete this task permanently?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete',
                            style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && mounted) {
                  await context
                      .read<TaskProvider>()
                      .deleteTask(widget.existingTask!.id);
                  if (mounted) {
                    AppUtils.showSuccessSnackBar(context, 'Task deleted');
                    Navigator.pop(context);
                  }
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              CustomTextField(
                controller: _titleController,
                label: 'Task Title',
                hint: 'e.g. Complete Chapter 5 notes',
                prefixIcon: Icons.task_alt_rounded,
                textCapitalization: TextCapitalization.sentences,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a task title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              CustomTextField(
                controller: _descriptionController,
                label: 'Description (Optional)',
                hint: 'Add more details about this task...',
                prefixIcon: Icons.description_outlined,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 24),

              // ── Priority Selection ─────────────────────────────────
              Text(
                'Priority',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  AppConstants.priorityLow,
                  AppConstants.priorityMedium,
                  AppConstants.priorityHigh,
                ].map((p) {
                  final color = AppUtils.getPriorityColor(p);
                  final isSelected = _priority == p;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _priority = p),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withOpacity(0.15)
                                : isDark
                                    ? AppColors.surfaceDark
                                    : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? color : AppColors.borderLight,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                AppUtils.getPriorityIcon(p),
                                color: color,
                                size: 20,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? color : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // ── Status Selection ──────────────────────────────────
              Text(
                'Status',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                items: [
                  AppConstants.statusTodo,
                  AppConstants.statusInProgress,
                  AppConstants.statusCompleted,
                ].map((s) {
                  return DropdownMenuItem(
                    value: s,
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppUtils.getStatusColor(s),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(s),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _status = val!),
              ),

              const SizedBox(height: 24),

              // ── Deadline Picker ───────────────────────────────────
              Text(
                'Deadline (Optional)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickDeadline,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.borderLight),
                    borderRadius: BorderRadius.circular(12),
                    color: isDark
                        ? AppColors.inputFillDark
                        : AppColors.inputFillLight,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _deadline != null
                            ? AppUtils.formatDate(_deadline!)
                            : 'Select deadline',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: _deadline != null
                              ? null
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                      const Spacer(),
                      if (_deadline != null)
                        GestureDetector(
                          onTap: () => setState(() => _deadline = null),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              LoadingButton(
                label: _isEditing ? 'Update Task' : 'Create Task',
                isLoading: _isLoading,
                onPressed: _saveTask,
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
