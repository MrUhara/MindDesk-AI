/// note_model.dart
/// Data model representing a note in MindDesk AI.
/// Maps to the 'notes' collection: notes/{noteId}

class NoteModel {
  final String id;          // Firestore document ID
  final String userId;      // Owner's Firebase UID
  final String title;       // Note title
  final String content;     // Note body text
  final String? summary;    // AI-generated summary (optional)
  final String? imageUrl;   // Optional attached image URL (Firebase Storage)
  final DateTime createdAt;
  final DateTime updatedAt;

  const NoteModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    this.summary,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  // ─── Factory: Build from Firestore document ───────────────────────────
  factory NoteModel.fromMap(Map<String, dynamic> map, String id) {
    return NoteModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      summary: map['summary'],
      imageUrl: map['imageUrl'],
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : DateTime.now(),
    );
  }

  // ─── Convert to Firestore map ─────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'content': content,
      'summary': summary,
      'imageUrl': imageUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  // ─── CopyWith for immutable updates ──────────────────────────────────
  NoteModel copyWith({
    String? title,
    String? content,
    String? summary,
    String? imageUrl,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
