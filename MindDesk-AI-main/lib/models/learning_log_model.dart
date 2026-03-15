/// learning_log_model.dart
/// Tracks student learning activities for analytics.

import 'package:cloud_firestore/cloud_firestore.dart';

class LearningLogModel {
  final String id;
  final String userId;
  final String topic;
  final String source; // PDF, AI_CHAT, FLASHCARD
  final DateTime createdAt;

  LearningLogModel({
    required this.id,
    required this.userId,
    required this.topic,
    required this.source,
    required this.createdAt,
  });

  factory LearningLogModel.fromFirestore(Map<String, dynamic> data, String id) {
    return LearningLogModel(
      id: id,
      userId: data['userId'] ?? '',
      topic: data['topic'] ?? 'General Study',
      source: data['source'] ?? 'AI_CHAT',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'topic': topic,
      'source': source,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
