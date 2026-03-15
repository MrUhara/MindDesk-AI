/// main_screen.dart
/// The main shell screen containing the Bottom Navigation Bar.
/// This is shown after successful authentication.
/// It manages which of the 5 tabs is currently visible.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../providers/note_provider.dart';
import '../providers/flashcard_provider.dart';
import '../providers/library_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/learning_tracker_provider.dart';
import '../core/theme/app_colors.dart';
import 'dashboard/dashboard_screen.dart';
import 'tasks/task_list_screen.dart';
import 'notes/notes_screen.dart';
import 'flashcards/flashcard_screen.dart';
import 'library/library_screen.dart';
import 'ai_assistant/ai_chat_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  String? _lastShownError;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
      _setupErrorListeners();
      _setupAuthListener();
      _setupTabListener();
    });
  }

  void _setupTabListener() {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.addListener(() {
      if (chatProvider.requestTabIndex != null) {
        final newIndex = chatProvider.requestTabIndex!;
        chatProvider.clearTabRequest();
        setState(() => _currentIndex = newIndex);
      }
    });
  }

  void _setupAuthListener() {
    final auth = context.read<AuthProvider>();
    auth.addListener(() {
      if (auth.isAuthenticated && auth.user != null) {
        if (_currentUserId != auth.user!.uid) {
           _loadAllData();
        }
      }
    });
  }

  void _loadAllData() {
    final auth = context.read<AuthProvider>();
    final userId = auth.user?.uid;

    if (userId == null) return;
    if (_currentUserId == userId) return;

    _currentUserId = userId;
    debugPrint('MainScreen: Loading all data for user $userId');
    
    context.read<TaskProvider>().loadTasks(userId);
    context.read<NoteProvider>().loadNotes(userId);
    context.read<FlashcardProvider>().loadFlashcards(userId);
    context.read<LibraryProvider>().loadLibrary(userId);
    context.read<LearningTrackerProvider>().loadLogs(userId);
  }

  void _setupErrorListeners() {
    Future.microtask(() {
      final taskProvider = context.read<TaskProvider>();
      final noteProvider = context.read<NoteProvider>();
      final flashcardProvider = context.read<FlashcardProvider>();
      final libraryProvider = context.read<LibraryProvider>();

      taskProvider.addListener(() => _handleProviderError(taskProvider.error, taskProvider.clearError));
      noteProvider.addListener(() => _handleProviderError(noteProvider.error, noteProvider.clearError));
      flashcardProvider.addListener(() => _handleProviderError(flashcardProvider.error, flashcardProvider.clearError));
      libraryProvider.addListener(() => _handleProviderError(libraryProvider.error, libraryProvider.clearError));
    });
  }

  void _handleProviderError(String? error, VoidCallback clear) {
    if (error == null || !mounted) return;
    if (error == _lastShownError) return; // Prevent duplicate snackbars

    _lastShownError = error;
    
    String message = error;
    if (error.contains('failed-precondition') || error.contains('index')) {
      message = 'Database index building. Live updates might be delayed for a few minutes.';
    } else if (error.contains('permission-denied')) {
      message = 'Access denied. Please check your App Check settings.';
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'OK', 
          textColor: Colors.white, 
          onPressed: () {
            _lastShownError = null;
            clear();
          }
        ),
      ),
    ).closed.then((_) {
      _lastShownError = null;
    });
    
    clear();
  }

  /// Public method so child widgets (like DashboardScreen) can trigger tab changes
  void _changeTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _showQuickCapture() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 24),
            const Text('Quick Capture', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 24),
            Row(
              children: [
                _buildQuickAction(
                  icon: Icons.assignment_rounded,
                  label: 'New Task',
                  color: const Color(0xFF6366F1),
                  onTap: () {
                    Navigator.pop(context);
                    _changeTab(1); // Task tab
                    // Future: Trigger the "Add Task" dialog directly
                  },
                ),
                const SizedBox(width: 16),
                _buildQuickAction(
                  icon: Icons.sticky_note_2_rounded,
                  label: 'New Note',
                  color: const Color(0xFFEC4899),
                  onTap: () {
                    Navigator.pop(context);
                    _changeTab(2); // Note tab
                    // Future: Nav to editor directly
                  },
                ),
                const SizedBox(width: 16),
                _buildQuickAction(
                  icon: Icons.smart_toy_rounded,
                  label: 'Ask AI',
                  color: const Color(0xFF10B981),
                  onTap: () {
                    Navigator.pop(context);
                    _changeTab(5); // AI tab
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // The main screens/tabs of the app
    final List<Widget> screens = [
      DashboardScreen(onTabChange: _changeTab),
      const TaskListScreen(),
      const NotesScreen(),
      const LibraryScreen(),
      const FlashcardScreen(),
      const AiChatScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        // IndexedStack keeps all screens alive (maintains scroll position, state)
        index: _currentIndex,
        children: screens,
      ),
      floatingActionButton: (_currentIndex == 1 || _currentIndex == 2 || _currentIndex == 4 || _currentIndex == 5)
        ? null 
        : FloatingActionButton(
            onPressed: _showQuickCapture,
            backgroundColor: AppColors.primary,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
          ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _changeTab,
          type: BottomNavigationBarType.fixed, // Better for multiple items
          selectedFontSize: 10,
          unselectedFontSize: 10,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.task_outlined),
              activeIcon: Icon(Icons.task_rounded),
              label: 'Tasks',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.sticky_note_2_outlined),
              activeIcon: Icon(Icons.sticky_note_2_rounded),
              label: 'Notes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.auto_stories_outlined),
              activeIcon: Icon(Icons.auto_stories_rounded),
              label: 'Library',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.style_outlined),
              activeIcon: Icon(Icons.style_rounded),
              label: 'Study',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.smart_toy_outlined),
              activeIcon: Icon(Icons.smart_toy_rounded),
              label: 'AI Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
