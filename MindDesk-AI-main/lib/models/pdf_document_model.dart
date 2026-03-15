/// pdf_document_model.dart
/// Represents a PDF document stored in the user's library.

import 'package:cloud_firestore/cloud_firestore.dart';

class PdfDocumentModel {
  final String id;
  final String userId;
  final String title;
  final String? fileUrl;   // Leave for future cloud sync
  final String? localPath; // Local path on the device
  final DateTime uploadedAt;
  final int chunkCount;

  PdfDocumentModel({
    required this.id,
    required this.userId,
    required this.title,
    this.fileUrl,
    this.localPath,
    required this.uploadedAt,
    required this.chunkCount,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'fileUrl': fileUrl,
      'localPath': localPath,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
      'chunkCount': chunkCount,
    };
  }

  factory PdfDocumentModel.fromFirestore(Map<String, dynamic> data, String id) {
    return PdfDocumentModel(
      id: id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      fileUrl: data['fileUrl'],
      localPath: data['localPath'],
      uploadedAt: (data['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      chunkCount: data['chunkCount'] ?? 0,
    );
  }
}
