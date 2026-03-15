/// learning_tracker_screen.dart
/// Visualizes study progress and AI-driven learning metrics.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/learning_tracker_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';

class LearningTrackerScreen extends StatefulWidget {
  const LearningTrackerScreen({super.key});

  @override
  State<LearningTrackerScreen> createState() => _LearningTrackerScreenState();
}

class _LearningTrackerScreenState extends State<LearningTrackerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.uid;
      if (userId != null) {
        context.read<LearningTrackerProvider>().loadLogs(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tracker = context.watch<LearningTrackerProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Learning Analytics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuickStats(tracker, isDark),
            const SizedBox(height: 32),
            const Text(
              'Recent Learning Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (tracker.logs.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text('No activities recorded yet. Start studying!', style: TextStyle(color: Colors.grey)),
              ))
            else
              ...tracker.recentActivity.map((log) => _ActivityItem(log: log)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(LearningTrackerProvider tracker, bool isDark) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: [
        _StatCard(
          label: 'PDFs Studied',
          value: tracker.pdfCount.toString(),
          icon: Icons.auto_stories_rounded,
          color: Colors.indigo,
        ),
        _StatCard(
          label: 'AI Chat Queries',
          value: tracker.chatCount.toString(),
          icon: Icons.smart_toy_rounded,
          color: AppColors.primary,
        ),
        _StatCard(
          label: 'Study Sessions',
          value: tracker.flashcardSessions.toString(),
          icon: Icons.timer_rounded,
          color: Colors.orange,
        ),
        _StatCard(
          label: 'Total Insights',
          value: tracker.logs.length.toString(),
          icon: Icons.lightbulb_rounded,
          color: Colors.amber,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  final Map<String, dynamic> log;
  const _ActivityItem({required this.log});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getSourceColor(log['source']).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(_getSourceIcon(log['source']), color: _getSourceColor(log['source']), size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log['topic'], style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  'via ${log['source']} • ${AppUtils.formatDateTime(log['date'])}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getSourceColor(String source) {
    switch (source) {
      case 'PDF': return Colors.redAccent;
      case 'AI_CHAT': return AppColors.primary;
      case 'FLASHCARD': return Colors.orange;
      default: return Colors.grey;
    }
  }

  IconData _getSourceIcon(String source) {
    switch (source) {
      case 'PDF': return Icons.picture_as_pdf_rounded;
      case 'AI_CHAT': return Icons.smart_toy_rounded;
      case 'FLASHCARD': return Icons.timer_rounded;
      default: return Icons.info_outline_rounded;
    }
  }
}
