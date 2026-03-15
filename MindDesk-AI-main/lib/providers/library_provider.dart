/// library_provider.dart
/// Manages the PDF Library and Personalized Learning Engine state.
/// This version uses Local File Storage for PDFs and Cloud Firestore for Knowledge.

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../services/firestore_service.dart';
import '../services/pdf_service.dart';
import '../services/local_db_service.dart';
import '../models/pdf_document_model.dart';
import '../models/pdf_chunk_model.dart';
import '../models/learning_log_model.dart';

class LibraryProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final PdfService _pdfService = PdfService();

  List<PdfDocumentModel> _pdfs = [];
  bool _isLoading = false;
  bool _isUploading = false;
  String? _error;

  List<PdfDocumentModel> get pdfs => _pdfs;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  String? get error => _error;

  /// Loads the user's PDF library from Firestore.
  void loadLibrary(String userId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getPdfs(userId).listen(
      (docs) {
        _pdfs = docs;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Library Stream Error: $e');
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Handles PDF local storage, text extraction, and chunking.
  Future<void> uploadPdf({
    required String userId,
    required File file,
    required String fileName,
  }) async {
    _isUploading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. SAVE FILE LOCALLY (Replaces Firebase Storage)
      final appDocsDir = await getApplicationDocumentsDirectory();
      final pdfDir = Directory('${appDocsDir.path}/pdfs/$userId');
      
      if (!await pdfDir.exists()) {
        await pdfDir.create(recursive: true);
      }

      final localFileName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final localFile = await file.copy('${pdfDir.path}/$localFileName');
      
      debugPrint('File saved locally at: ${localFile.path}');

      // 2. Extract Text & Chunking (Still happens locally)
      final chunksData = await _pdfService.getPageChunks(file);

      // 3. Save Metadata to Firestore (Cloud Sync)
      final pdfDoc = PdfDocumentModel(
        id: '', // Auto-gen
        userId: userId,
        title: fileName,
        fileUrl: null, // No cloud URL needed now
        localPath: localFile.path, // Store the local path
        uploadedAt: DateTime.now(),
        chunkCount: chunksData.length,
      );

      final docId = await _firestoreService.addPdfDocument(pdfDoc);

      // 4. Save Chunks to LOCAL SQLITE (Crucial for AI RAG)
      final chunks = chunksData.map((data) => PdfChunkModel(
        id: '',
        userId: userId,
        docId: docId,
        text: data['text'],
        pageNumber: data['page'],
      )).toList();

      await LocalDbService.instance.saveChunks(chunks);

      // 5. Log activity
      await _firestoreService.logActivity(LearningLogModel(
        id: '',
        userId: userId,
        topic: fileName,
        source: 'PDF',
        createdAt: DateTime.now(),
      ));

    } catch (e) {
      debugPrint('Upload Error: $e');
      _error = e.toString();
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  /// Deletes a PDF (metadata and chunks).
  Future<void> deletePdf(String docId) async {
    // Delete from Firestore Metadata
    await _firestoreService.deletePdf(docId);
    // Delete from Local SQLite
    await LocalDbService.instance.deleteChunks(docId);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
