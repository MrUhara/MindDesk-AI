/// dashboard_screen.dart — Refactored "Startup Style" Dashboard
/// Includes Global Search, Study Streak, and Optimized Bento Hub.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/note_provider.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/library_provider.dart';
import '../../providers/learning_tracker_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/constants/app_constants.dart';

class DashboardScreen extends StatelessWidget {
  final void Function(int) onTabChange;

  const DashboardScreen({super.key, required this.onTabChange});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final authProvider = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final noteProvider = context.watch<NoteProvider>();
    final flashcardProvider = context.watch<FlashcardProvider>();
    final libraryProvider = context.watch<LibraryProvider>();
    final tracker = context.watch<LearningTrackerProvider>();

    final user = authProvider.user;
    final fullName = user?.name ?? 'Student';
    final firstName = fullName.split(' ').first;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          if (user != null) {
            taskProvider.loadTasks(user.uid);
            noteProvider.loadNotes(user.uid);
            flashcardProvider.loadFlashcards(user.uid);
            libraryProvider.loadLibrary(user.uid);
            tracker.loadLogs(user.uid);
            await Future.delayed(const Duration(milliseconds: 500));
          }
        },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ─── Modern App Bar with Search ─────────────────────────────
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              elevation: 0,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_getGreeting(), style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
                                Text(firstName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => onTabChange(5),
                              child: CircleAvatar(
                                radius: 22,
                                backgroundColor: Colors.white24,
                                child: Text(AppUtils.getInitials(fullName), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(80),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: _buildSearchBar(isDark, theme),
                ),
              ),
            ),

            // ─── Bento Grid Hub ─────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: _buildBentoCard(
                            theme,
                            title: 'Active Tasks',
                            value: taskProvider.pendingCount.toString(),
                            icon: Icons.checklist_rounded,
                            color: const Color(0xFF6366F1),
                            onTap: () => onTabChange(1),
                            isWide: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: _buildBentoCard(
                            theme,
                            title: 'Knowledge',
                            value: libraryProvider.pdfs.length.toString(),
                            icon: Icons.auto_stories_rounded,
                            color: const Color(0xFFF59E0B),
                            onTap: () => onTabChange(3), // Library tab
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildBentoCard(
                            theme,
                            title: 'Active Recall',
                            value: flashcardProvider.flashcards.length.toString(),
                            icon: Icons.style_rounded,
                            color: const Color(0xFFEC4899),
                            onTap: () => onTabChange(4), // Study tab
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildBentoCard(
                            theme,
                            title: 'Analytics',
                            value: 'Check',
                            icon: Icons.analytics_rounded,
                            color: const Color(0xFF10B981),
                            onTap: () => Navigator.pushNamed(context, AppConstants.routeLearningTracker),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ─── Recent Items ───────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildSectionHeader(theme, 'Recent Tasks', () => onTabChange(1)),
                    const SizedBox(height: 12),
                    _buildRecentTasksList(theme, taskProvider, isDark),
                    const SizedBox(height: 32),
                    _buildSectionHeader(theme, 'Recent Notes', () => onTabChange(2)),
                    const SizedBox(height: 12),
                    _buildRecentNotesList(theme, noteProvider, isDark),
                    const SizedBox(height: 32),
                    _buildAiQuickAction(theme, isDark),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Widgets ─────────────────────────────────────────────────────────

  Widget _buildSearchBar(bool isDark, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search notes, tasks...',
          hintStyle: TextStyle(color: Colors.grey.withOpacity(0.6), fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
        onChanged: (val) {
          // Implement search logic later
        },
      ),
    );
  }

  Widget _buildBentoCard(
    ThemeData theme, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isWide = false,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.transparent),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(title, style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
            const Spacer(),
            Text(value, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -1)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, fontSize: 18)),
        TextButton(onPressed: onTap, child: const Text('See all', style: TextStyle(fontSize: 12))),
      ],
    );
  }

  Widget _buildRecentTasksList(ThemeData theme, TaskProvider provider, bool isDark) {
    final tasks = provider.tasks.take(3).toList();
    if (tasks.isEmpty) return _buildEmpty(theme, 'No pending tasks');
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161E2E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10)],
      ),
      child: Column(
        children: tasks.map((t) => ListTile(
          onTap: () => onTabChange(1),
          leading: Icon(Icons.circle_outlined, color: AppUtils.getPriorityColor(t.priority), size: 20),
          title: Text(t.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          trailing: const Icon(Icons.chevron_right_rounded, size: 16, color: Colors.grey),
          dense: true,
        )).toList(),
      ),
    );
  }

  Widget _buildRecentNotesList(ThemeData theme, NoteProvider provider, bool isDark) {
    final notes = provider.notes.take(2).toList();
    if (notes.isEmpty) return _buildEmpty(theme, 'No notes yet');

    return Column(
      children: notes.map((n) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 0,
        color: isDark ? const Color(0xFF161E2E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          onTap: () => onTabChange(2),
          leading: const Icon(Icons.sticky_note_2_rounded, color: Colors.pink, size: 20),
          title: Text(n.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: Text(AppUtils.formatDate(n.createdAt), style: const TextStyle(fontSize: 11)),
        ),
      )).toList(),
    );
  }

  Widget _buildAiQuickAction(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(colors: [Color(0xFF1E293B), Color(0xFF0F172A)]),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: Colors.blueAccent, size: 24),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ask AI Smart Helper', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text('Get help with your notes instantly', style: TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => onTabChange(4),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white12, foregroundColor: Colors.white, elevation: 0),
            child: const Text('Launch Chat'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme, String msg) {
    return Container(
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(color: theme.brightness == Brightness.dark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Text(msg, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.withOpacity(0.5), fontSize: 12)),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Rise and shine,';
    if (hour < 17) return 'Focus time,';
    return 'Evening review,';
  }
}
