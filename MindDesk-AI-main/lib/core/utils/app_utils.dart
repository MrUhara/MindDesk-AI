/// app_utils.dart
/// Utility functions and helpers used across the MindDesk AI app.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../constants/app_constants.dart';

class AppUtils {
  AppUtils._();

  // ─── Date Formatting ─────────────────────────────────────────────────────

  /// Format a DateTime to a readable string like "Mar 15, 2025"
  static String formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  /// Format a DateTime including time like "Mar 15, 2025 at 3:30 PM"
  static String formatDateTime(DateTime date) {
    return DateFormat('MMM d, yyyy • h:mm a').format(date);
  }

  /// Returns how many days are remaining until a deadline
  static String daysRemaining(DateTime deadline) {
    final now = DateTime.now();
    final diff = deadline.difference(now).inDays;
    if (diff < 0) return 'Overdue';
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    return 'Due in $diff days';
  }

  // ─── Priority Helpers ─────────────────────────────────────────────────────

  /// Returns the color associated with a task priority level
  static Color getPriorityColor(String priority) {
    switch (priority) {
      case AppConstants.priorityHigh:
        return AppColors.priorityHigh;
      case AppConstants.priorityMedium:
        return AppColors.priorityMedium;
      case AppConstants.priorityLow:
        return AppColors.priorityLow;
      default:
        return AppColors.priorityLow;
    }
  }

  /// Returns the icon for a priority level
  static IconData getPriorityIcon(String priority) {
    switch (priority) {
      case AppConstants.priorityHigh:
        return Icons.keyboard_double_arrow_up_rounded;
      case AppConstants.priorityMedium:
        return Icons.drag_handle_rounded;
      case AppConstants.priorityLow:
        return Icons.keyboard_double_arrow_down_rounded;
      default:
        return Icons.drag_handle_rounded;
    }
  }

  // ─── Status Helpers ───────────────────────────────────────────────────────

  /// Returns the color associated with a task status
  static Color getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusTodo:
        return AppColors.statusTodo;
      case AppConstants.statusInProgress:
        return AppColors.statusInProgress;
      case AppConstants.statusCompleted:
        return AppColors.statusDone;
      default:
        return AppColors.statusTodo;
    }
  }

  // ─── Snackbar Helpers ─────────────────────────────────────────────────────

  /// Shows a success snackbar at the bottom of the screen
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// Shows an error snackbar at the bottom of the screen
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ─── Initials Helper ─────────────────────────────────────────────────────

  /// Extracts initials from a full name (e.g. "John Doe" → "JD")
  static String getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  // ─── Text Truncation ─────────────────────────────────────────────────────

  /// Truncates text to a max character count with ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}
