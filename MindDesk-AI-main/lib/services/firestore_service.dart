/// firestore_service.dart
/// Handles all Firestore database operations for MindDesk AI.
/// This service centralizes all data access logic — following the
/// Repository Pattern — so UI code never talks to Firestore directly.
///
/// Collections handled:
///   - tasks
///   - notes
///   - flashcards
///   - chats

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import '../models/note_model.dart';
import '../models/flashcard_model.dart';
import '../models/chat_model.dart';
import '../models/pdf_document_model.dart';
import '../models/learning_log_model.dart';
import '../core/constants/app_constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ═══════════════════════════════════════════════════════════════════════
  // TASKS
  // ═══════════════════════════════════════════════════════════════════════

  /// Returns a real-time stream of all tasks for a given user,
  /// ordered by creation date (newest first).
  Stream<List<TaskModel>> getTasks(String userId) {
    return _db
        .collection(AppConstants.colTasks)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Adds a new task document to Firestore.
  /// [TaskModel.id] is ignored — Firestore auto-generates the document ID.
  Future<void> addTask(TaskModel task) async {
    await _db.collection(AppConstants.colTasks).add(task.toMap());
  }

  /// Updates an existing task document by its [taskId].
  Future<void> updateTask(String taskId, Map<String, dynamic> data) async {
    await _db
        .collection(AppConstants.colTasks)
        .doc(taskId)
        .update(data);
  }

  /// Deletes a task document from Firestore permanently.
  Future<void> deleteTask(String taskId) async {
    await _db.collection(AppConstants.colTasks).doc(taskId).delete();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // NOTES
  // ═══════════════════════════════════════════════════════════════════════

  /// Returns a real-time stream of all notes for a given user.
  Stream<List<NoteModel>> getNotes(String userId) {
    return _db
        .collection(AppConstants.colNotes)
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => NoteModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Adds a new note to Firestore. Returns the auto-generated document ID.
  Future<String> addNote(NoteModel note) async {
    final doc = await _db
        .collection(AppConstants.colNotes)
        .add(note.toMap());
    return doc.id;
  }

  /// Updates an existing note document by its [noteId].
  Future<void> updateNote(String noteId, Map<String, dynamic> data) async {
    await _db
        .collection(AppConstants.colNotes)
        .doc(noteId)
        .update(data);
  }

  /// Deletes a note document from Firestore.
  Future<void> deleteNote(String noteId) async {
    await _db.collection(AppConstants.colNotes).doc(noteId).delete();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // FLASHCARDS
  // ═══════════════════════════════════════════════════════════════════════

  /// Returns a real-time stream of all flashcards for a given user.
  Stream<List<FlashcardModel>> getFlashcards(String userId) {
    return _db
        .collection(AppConstants.colFlashcards)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => FlashcardModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Adds a single flashcard to Firestore.
  Future<void> addFlashcard(FlashcardModel card) async {
    await _db.collection(AppConstants.colFlashcards).add(card.toMap());
  }

  /// Batch-adds multiple flashcards (used when AI generates multiple at once).
  Future<void> addFlashcardsBatch(List<FlashcardModel> cards) async {
    final WriteBatch batch = _db.batch();
    for (final card in cards) {
      final ref = _db.collection(AppConstants.colFlashcards).doc();
      batch.set(ref, card.toMap());
    }
    await batch.commit();
  }

  /// Updates a flashcard's 'isKnown' status.
  Future<void> updateFlashcardStatus(String cardId, bool isKnown) async {
    await _db
        .collection(AppConstants.colFlashcards)
        .doc(cardId)
        .update({'isKnown': isKnown});
  }

  /// Deletes a flashcard from Firestore.
  Future<void> deleteFlashcard(String cardId) async {
    await _db.collection(AppConstants.colFlashcards).doc(cardId).delete();
  }

  /// Resets 'isKnown' status for all flashcards of a user.
  Future<void> resetFlashcardsProgress(String userId) async {
    final snap = await _db
        .collection(AppConstants.colFlashcards)
        .where('userId', isEqualTo: userId)
        .get();

    final WriteBatch batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isKnown': false});
    }
    await batch.commit();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // CHAT HISTORY
  // ═══════════════════════════════════════════════════════════════════════

  /// Returns a real-time stream of all chat messages for a given user,
  /// ordered from oldest to newest for correct chat display.
  Stream<List<ChatModel>> getChatHistory(String userId) {
    return _db
        .collection(AppConstants.colChats)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ChatModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Saves a completed chat exchange (user message + AI response) to Firestore.
  Future<void> saveChatMessage(ChatModel chat) async {
    await _db.collection(AppConstants.colChats).add(chat.toMap());
  }

  /// Clears all chat history for a user (used in "Clear Chat" feature).
  Future<void> clearChatHistory(String userId) async {
    final snap = await _db
        .collection(AppConstants.colChats)
        .where('userId', isEqualTo: userId)
        .get();

    final WriteBatch batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // PDF LIBRARY & LEARNING ENGINE
  // ═══════════════════════════════════════════════════════════════════════

  /// Streams PDF documents uploaded by the user.
  Stream<List<PdfDocumentModel>> getPdfs(String userId) {
    return _db
        .collection(AppConstants.colPdfs)
        .where('userId', isEqualTo: userId)
        .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => PdfDocumentModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  /// Adds a PDF document entry.
  Future<String> addPdfDocument(PdfDocumentModel pdf) async {
    final doc = await _db.collection(AppConstants.colPdfs).add(pdf.toFirestore());
    return doc.id;
  }

  /// Deletes a PDF metadata document
  Future<void> deletePdf(String docId) async {
    await _db.collection(AppConstants.colPdfs).doc(docId).delete();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // LEARNING TRACKER
  // ═══════════════════════════════════════════════════════════════════════

  /// Log a learning activity.
  Future<void> logActivity(LearningLogModel log) async {
    await _db.collection(AppConstants.colLearningLogs).add(log.toFirestore());
  }

  /// Streams learning logs.
  Stream<List<LearningLogModel>> getLearningLogs(String userId) {
    return _db
        .collection(AppConstants.colLearningLogs)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => LearningLogModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }
}
