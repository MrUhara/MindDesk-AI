/// flashcard_model.dart
/// Data model representing a flashcard in MindDesk AI.
/// Maps to the 'flashcards' collection: flashcards/{cardId}
/// Flashcards can be created manually or AI-generated from notes.

class FlashcardModel {
  final String id;          // Firestore document ID
  final String userId;      // Owner's Firebase UID
  final String question;    // Front of the card — the question
  final String answer;      // Back of the card — the answer
  final String? sourceNoteId; // Optional — which note this was generated from
  final bool isKnown;       // Whether user marked as 'Known'
  final DateTime createdAt;

  const FlashcardModel({
    required this.id,
    required this.userId,
    required this.question,
    required this.answer,
    this.sourceNoteId,
    this.isKnown = false,
    required this.createdAt,
  });

  // ─── Factory: Build from Firestore document ───────────────────────────
  factory FlashcardModel.fromMap(Map<String, dynamic> map, String id) {
    return FlashcardModel(
      id: id,
      userId: map['userId'] ?? '',
      question: map['question'] ?? '',
      answer: map['answer'] ?? '',
      sourceNoteId: map['sourceNoteId'],
      isKnown: map['isKnown'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
    );
  }

  // ─── Convert to Firestore map ─────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'question': question,
      'answer': answer,
      'sourceNoteId': sourceNoteId,
      'isKnown': isKnown,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  // ─── CopyWith for marking as known/unknown ───────────────────────────
  FlashcardModel copyWith({bool? isKnown}) {
    return FlashcardModel(
      id: id,
      userId: userId,
      question: question,
      answer: answer,
      sourceNoteId: sourceNoteId,
      isKnown: isKnown ?? this.isKnown,
      createdAt: createdAt,
    );
  }
}
