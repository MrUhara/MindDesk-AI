/// flashcard_provider.dart
/// State management for the flashcard learning module using Provider.

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';
import '../services/ai_service.dart';
import '../models/flashcard_model.dart';

class FlashcardProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // ─── State ────────────────────────────────────────────────────────────
  List<FlashcardModel> _flashcards = [];
  bool _isLoading = false;
  bool _isGenerating = false;
  String? _error;
  StreamSubscription<List<FlashcardModel>>? _subscription;

  // ─── Getters ──────────────────────────────────────────────────────────
  List<FlashcardModel> get flashcards => _flashcards;
  bool get isLoading => _isLoading;
  bool get isGenerating => _isGenerating;
  String? get error => _error;

  /// How many flashcards are marked as known
  int get knownCount => _flashcards.where((c) => c.isKnown).length;

  /// How many flashcards still need review
  int get reviewCount => _flashcards.where((c) => !c.isKnown).length;

  /// Progress percentage (0.0 to 1.0)
  double get progressPercent {
    if (_flashcards.isEmpty) return 0.0;
    return knownCount / _flashcards.length;
  }

  // ─── Load Flashcards ──────────────────────────────────────────────────
  Future<void> loadFlashcards(String userId) async {
    _subscription?.cancel(); // Cancel any existing subscription first
    _isLoading = true;
    notifyListeners();

    _subscription = _firestoreService.getFlashcards(userId).listen(
      (cards) {
        _flashcards = cards;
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

  // ─── Add Manual Flashcard ─────────────────────────────────────────────
  Future<void> addFlashcard({
    required String userId,
    required String question,
    required String answer,
    String? sourceNoteId,
  }) async {
    try {
      final card = FlashcardModel(
        id: '',
        userId: userId,
        question: question,
        answer: answer,
        sourceNoteId: sourceNoteId,
        createdAt: DateTime.now(),
      );
      await _firestoreService.addFlashcard(card);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ─── Generate Flashcards from AI ──────────────────────────────────────
  /// Uses the AI service to generate flashcards from note content,
  /// then saves them all to Firestore in a batch operation.
  Future<int> generateFlashcardsFromNote({
    required String userId,
    required String noteContent,
    required AiService aiService,
    String? sourceNoteId,
  }) async {
    _isGenerating = true;
    notifyListeners();

    try {
      // Request AI to generate QA pairs
      final pairs = await aiService.generateFlashcards(noteContent);

      // Convert the AI response into FlashcardModel objects
      final cards = pairs.map((pair) => FlashcardModel(
            id: '',
            userId: userId,
            question: pair['question'] ?? '',
            answer: pair['answer'] ?? '',
            sourceNoteId: sourceNoteId,
            createdAt: DateTime.now(),
          )).toList();

      // Batch-save to Firestore for efficiency
      await _firestoreService.addFlashcardsBatch(cards);

      return cards.length; // Return the number of cards generated
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return 0;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // ─── Mark as Known / Review Later ─────────────────────────────────────
  Future<void> markAsKnown(String cardId) async {
    await _firestoreService.updateFlashcardStatus(cardId, true);
  }

  Future<void> markForReview(String cardId) async {
    await _firestoreService.updateFlashcardStatus(cardId, false);
  }

  /// Deletes a flashcard from Firestore.
  Future<void> deleteFlashcard(String cardId) async {
    try {
      await _firestoreService.deleteFlashcard(cardId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Resets progress for all flashcards of a user.
  Future<void> resetProgress(String userId) async {
    try {
      await _firestoreService.resetFlashcardsProgress(userId);
    } catch (e) {
      _error = e.toString();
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
    _flashcards = [];
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
