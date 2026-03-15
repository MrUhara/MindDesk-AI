/// pdf_viewer_screen.dart
/// View PDF content and trigger AI learning actions.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:provider/provider.dart';
import '../../models/pdf_document_model.dart';
import '../../providers/chat_provider.dart';
import '../../providers/library_provider.dart';
import '../../core/utils/app_utils.dart';
import '../../core/theme/app_colors.dart';

class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({super.key});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  int _totalPages = 0;
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final pdf = ModalRoute.of(context)!.settings.arguments as PdfDocumentModel;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(pdf.title, style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            onPressed: () => _confirmDelete(context, pdf.id),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── PDF VIEW AREA ───────────────────────────────────────────
          Expanded(
            child: (pdf.localPath != null && File(pdf.localPath!).existsSync())
                ? Stack(
                    children: [
                      PDFView(
                        filePath: pdf.localPath,
                        enableSwipe: true,
                        swipeHorizontal: false,
                        autoSpacing: false,
                        pageFling: false,
                        onRender: (pages) => setState(() => _totalPages = pages ?? 0),
                        onViewCreated: (controller) {},
                        onPageChanged: (page, total) => setState(() => _currentPage = page ?? 0),
                      ),
                      if (_totalPages > 0)
                        Positioned(
                          bottom: 20,
                          right: 20,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${_currentPage + 1} / $_totalPages',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                    ],
                  )
                : _buildFileNotFound(pdf),
          ),
          
          // ── ACTION DRAWER ───────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: Colors.blueAccent, size: 20),
                    const SizedBox(width: 8),
                    Text('AI Study Assistant', style: TextStyle(fontWeight: FontWeight.w800, color: isDark ? Colors.white : Colors.black87)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _generateFlashcards(context, pdf),
                        icon: const Icon(Icons.style_rounded, size: 18),
                        label: const Text('Flashcards'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: isDark ? Colors.blueAccent.withOpacity(0.5) : Colors.blueAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _askAiAboutPdf(context, pdf),
                        icon: const Icon(Icons.forum_rounded, size: 18),
                        label: const Text('Ask AI Chat'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileNotFound(PdfDocumentModel pdf) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.file_present_rounded, size: 80, color: Colors.grey),
            const SizedBox(height: 24),
            const Text('Local File Not Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              'The PDF file for "${pdf.title}" is missing from this device. Please re-upload it to enable viewing.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateFlashcards(BuildContext context, PdfDocumentModel pdf) async {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setInitialPrompt(
      "Please generate some flashcards based on the document '${pdf.title}'.",
      jumpToTab: 5,
      sourceTitle: pdf.title,
    );
     AppUtils.showSuccessSnackBar(context, 'Switching to AI Assistant...');
     Navigator.pop(context); // Go back to Library, which will then trigger MainScreen to switch tabs
  }

  void _askAiAboutPdf(BuildContext context, PdfDocumentModel pdf) {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setInitialPrompt(
      "I have a question about the document '${pdf.title}': ",
      jumpToTab: 5,
      sourceTitle: pdf.title,
    );
    Navigator.pop(context);
    AppUtils.showSuccessSnackBar(context, 'Switching to AI Assistant...');
  }

  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove from Library?'),
        content: const Text('This will delete the knowledge chunks from the cloud. The local file will remain on your device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<LibraryProvider>().deletePdf(docId);
              Navigator.pop(ctx);
              Navigator.pop(context);
              AppUtils.showSuccessSnackBar(context, 'Document removed');
            },
            child: const Text('Remove', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
