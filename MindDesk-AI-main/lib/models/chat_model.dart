/// chat_model.dart
/// Data model representing a single chat message exchange in MindDesk AI.
/// Maps to the 'chats' collection: chats/{chatId}

class ChatModel {
  final String id;        // Firestore document ID
  final String userId;    // Owner's Firebase UID
  final String message;   // The user's message
  final String response;  // The AI's response
  final DateTime timestamp;
  final String? contextSource; // e.g., 'PDF', 'GENERAL'
  final String? sourceDocument; // e.g., 'Introduction_to_AI.pdf'

  const ChatModel({
    required this.id,
    required this.userId,
    required this.message,
    required this.response,
    required this.timestamp,
    this.contextSource,
    this.sourceDocument,
  });

  // ─── Factory: Build from Firestore document ───────────────────────────
  factory ChatModel.fromMap(Map<String, dynamic> map, String id) {
    return ChatModel(
      id: id,
      userId: map['userId'] ?? '',
      message: map['message'] ?? '',
      response: map['response'] ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'])
          : DateTime.now(),
      contextSource: map['contextSource'] as String?,
      sourceDocument: map['sourceDocument'] as String?,
    );
  }

  // ─── Convert to Firestore map ─────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'message': message,
      'response': response,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'contextSource': contextSource,
      'sourceDocument': sourceDocument,
    };
  }
}
