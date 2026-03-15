/// pdf_service.dart
/// Handles PDF text extraction and chunking for the Learning Engine.

import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfService {
  /// Extracts text from a PDF file.
  Future<String> extractText(File file) async {
    try {
      final PdfDocument document = PdfDocument(inputBytes: await file.readAsBytes());
      String text = PdfTextExtractor(document).extractText();
      document.dispose();
      return text;
    } catch (e) {
      throw 'Failed to extract text: $e';
    }
  }

  /// Splits text into chunks of approximately [chunkSize] words.
  List<String> splitText(String text, {int chunkSize = 400}) {
    final List<String> words = text.split(RegExp(r'\s+'));
    final List<String> chunks = [];

    for (var i = 0; i < words.length; i += chunkSize) {
      final end = (i + chunkSize < words.length) ? i + chunkSize : words.length;
      chunks.add(words.sublist(i, end).join(' '));
    }

    return chunks;
  }

  /// Advanced chunking: Splits text by pages to maintain context integrity.
  Future<List<Map<String, dynamic>>> getPageChunks(File file) async {
    final PdfDocument document = PdfDocument(inputBytes: await file.readAsBytes());
    final List<Map<String, dynamic>> chunks = [];
    
    for (int i = 0; i < document.pages.count; i++) {
       String pageText = PdfTextExtractor(document).extractText(startPageIndex: i, endPageIndex: i);
       if (pageText.trim().isNotEmpty) {
         chunks.add({
           'text': pageText.trim(),
           'page': i + 1,
         });
       }
    }
    
    document.dispose();
    return chunks;
  }
}
