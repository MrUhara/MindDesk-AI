/// pdf_chunk_model.dart
/// Represents a fragmented part of a PDF for RAG context retrieval.

class PdfChunkModel {
  final String id;
  final String userId; // Required for security
  final String docId;
  final String text;
  final int pageNumber;

  PdfChunkModel({
    required this.id,
    required this.userId,
    required this.docId,
    required this.text,
    required this.pageNumber,
  });

  factory PdfChunkModel.fromFirestore(Map<String, dynamic> data, String id) {
    return PdfChunkModel(
      id: id,
      userId: data['userId'] ?? '',
      docId: data['docId'] ?? '',
      text: data['text'] ?? '',
      pageNumber: data['pageNumber'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'docId': docId,
      'text': text,
      'pageNumber': pageNumber,
    };
  }
}
