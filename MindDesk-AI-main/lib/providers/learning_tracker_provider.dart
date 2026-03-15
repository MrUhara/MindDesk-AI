/// learning_tracker_provider.dart
/// Manages learning activity data and stats for the dashboard.

import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';
import '../models/learning_log_model.dart';

class LearningTrackerProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<LearningLogModel> _logs = [];
  bool _isLoading = false;

  List<LearningLogModel> get logs => _logs;
  bool get isLoading => _isLoading;

  void loadLogs(String userId) {
    _isLoading = true;
    _firestoreService.getLearningLogs(userId).listen((data) {
      _logs = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  // Analytics Helpers
  int get pdfCount => _logs.where((l) => l.source == 'PDF').length;
  int get chatCount => _logs.where((l) => l.source == 'AI_CHAT').length;
  int get flashcardSessions => _logs.where((l) => l.source == 'FLASHCARD').length;

  List<Map<String, dynamic>> get recentActivity {
    // Return top 5 logs
    return _logs.take(5).map((l) => {
      'topic': l.topic,
      'source': l.source,
      'date': l.createdAt,
    }).toList();
  }
}
