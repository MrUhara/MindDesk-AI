/// app_colors.dart
/// Centralized color palette for MindDesk AI.
/// All colors used throughout the app should be referenced from here
/// to ensure consistency and easy updates.

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── Brand Colors ────────────────────────────────────────────────────────
  /// Primary brand color — indigo/violet (SaaS-style)
  static const Color primary = Color(0xFF4F46E5);

  /// Light variant of primary (used for backgrounds/chips)
  static const Color primaryLight = Color(0xFFEEF2FF);

  /// Darker primary for pressed states
  static const Color primaryDark = Color(0xFF4338CA);

  // ─── Accent Colors ───────────────────────────────────────────────────────
  static const Color accent = Color(0xFF06B6D4);        // Cyan
  static const Color success = Color(0xFF10B981);       // Green
  static const Color warning = Color(0xFFF59E0B);       // Amber
  static const Color error = Color(0xFFEF4444);         // Red

  // ─── Priority Colors ─────────────────────────────────────────────────────
  static const Color priorityHigh = Color(0xFFEF4444);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityLow = Color(0xFF10B981);

  // ─── Task Status Colors ──────────────────────────────────────────────────
  static const Color statusTodo = Color(0xFF94A3B8);
  static const Color statusInProgress = Color(0xFF3B82F6);
  static const Color statusDone = Color(0xFF10B981);

  // ─── Light Mode Colors ───────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFF9FAFB);
  static const Color surfaceLight = Colors.white;
  static const Color textPrimaryLight = Color(0xFF111827);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color inputFillLight = Color(0xFFF9FAFB);

  // ─── Dark Mode Colors ────────────────────────────────────────────────────
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardDark = Color(0xFF243044);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color borderDark = Color(0xFF334155);
  static const Color inputFillDark = Color(0xFF1E293B);

  // ─── Gradient ─────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF06B6D4)],
  );
}
