/// note_provider.dart
/// State management for the notes module using Provider.

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';
import '../services/ai_service.dart';
import '../models/note_model.dart';

class NoteProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // ─── State ────────────────────────────────────────────────────────────
  List<NoteModel> _notes = [];
  bool _isLoading = false;
  bool _isSummarizing = false;
  String? _error;
  StreamSubscription<List<NoteModel>>? _subscription;

  // ─── Getters ──────────────────────────────────────────────────────────
  List<NoteModel> get notes => _notes;
  bool get isLoading => _isLoading;
  bool get isSummarizing => _isSummarizing;
  String? get error => _error;
  int get noteCount => _notes.length;

  // ─── Load Notes ───────────────────────────────────────────────────────
  Future<void> loadNotes(String userId) async {
    _subscription?.cancel(); // Cancel any existing subscription first
    _isLoading = true;
    notifyListeners();

    _subscription = _firestoreService.getNotes(userId).listen(
      (notes) {
        _notes = notes;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // ─── Add Note ─────────────────────────────────────────────────────────
  Future<String?> addNote({
    required String userId,
    required String title,
    required String content,
    String? imageUrl,
  }) async {
    try {
      final note = NoteModel(
        id: '',
        userId: userId,
        title: title,
        content: content,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final id = await _firestoreService.addNote(note);
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ─── Update Note ──────────────────────────────────────────────────────
  Future<void> updateNote(
    String noteId,
    String title,
    String content, {
    String? imageUrl,
  }) async {
    try {
      await _firestoreService.updateNote(noteId, {
        'title': title,
        'content': content,
        'imageUrl': imageUrl,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ─── Delete Note ──────────────────────────────────────────────────────
  Future<void> deleteNote(String noteId) async {
    try {
      await _firestoreService.deleteNote(noteId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ─── AI Summarize Note ────────────────────────────────────────────────
  /// Sends note content to the AI and saves the returned summary to Firestore.
  Future<String?> summarizeNote({
    required String noteId,
    required String content,
    required AiService aiService,
  }) async {
    _isSummarizing = true;
    notifyListeners();
    try {
      final summary = await aiService.summarizeNote(content);
      // Save summary back to Firestore
      await _firestoreService.updateNote(noteId, {'summary': summary});
      return summary;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    } finally {
      _isSummarizing = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Cancels subscriptions and clears data. Called on logout.
  void clearData() {
    _subscription?.cancel();
    _subscription = null;
    _notes = [];
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
