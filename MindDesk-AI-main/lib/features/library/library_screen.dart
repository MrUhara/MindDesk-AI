/// library_screen.dart
/// The PDF Library module where students manage their study materials.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../models/pdf_document_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/constants/app_constants.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.uid;
      if (userId != null) {
        context.read<LibraryProvider>().loadLibrary(userId);
      }
    });
  }

  Future<void> _pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final fileName = result.files.single.name;
      final userId = context.read<AuthProvider>().user!.uid;

      if (mounted) {
        await context.read<LibraryProvider>().uploadPdf(
          userId: userId,
          file: file,
          fileName: fileName,
        );
        
        if (mounted) {
          final error = context.read<LibraryProvider>().error;
          if (error != null) {
            AppUtils.showErrorSnackBar(context, error);
            context.read<LibraryProvider>().clearError();
          } else {
            AppUtils.showSuccessSnackBar(context, 'PDF processed & learning base updated! 🧠');
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final libraryProvider = context.watch<LibraryProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Study Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => _showRAGInfo(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Header Area ─────────────────────────────────────────────
          _buildUploadSection(isDark, libraryProvider.isUploading),

          // ── List Area ───────────────────────────────────────────────
          Expanded(
            child: libraryProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : libraryProvider.pdfs.isEmpty
                    ? _buildEmptyState(theme)
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: libraryProvider.pdfs.length,
                        itemBuilder: (context, index) {
                          final pdf = libraryProvider.pdfs[index];
                          return _PdfCard(pdf: pdf);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadSection(bool isDark, bool isUploading) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        border: Border(bottom: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
      ),
      child: Column(
        children: [
          Text(
            'Personalized Learning Engine',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Upload PDFs to train your personal AI tutor on your specific materials.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: isUploading ? null : _pickAndUpload,
              icon: isUploading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.upload_file_rounded),
              label: Text(isUploading ? 'Extracting Text...' : 'Upload Study Material'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_stories_rounded, size: 80, color: AppColors.primary.withOpacity(0.2)),
            const SizedBox(height: 20),
            const Text(
              'Library is Empty',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Upload your lecture slides or textbooks to unlock AI knowledge retrieval.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showRAGInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('How it Works'),
        content: const Text(
          '1. You upload a PDF.\n'
          '2. MindDesk AI extracts and splits the text into searchable chunks.\n'
          '3. When you ask the AI Assistant a question, it retrieves relevant parts of your document to give a personalized answer.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it')),
        ],
      ),
    );
  }
}

class _PdfCard extends StatelessWidget {
  final PdfDocumentModel pdf;
  const _PdfCard({required this.pdf});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
        ),
        title: Text(
          pdf.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${pdf.chunkCount} knowledge chunks • ${AppUtils.formatDate(pdf.uploadedAt)}',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () {
          Navigator.pushNamed(
            context, 
            AppConstants.routePdfViewer,
            arguments: pdf,
          );
        },
      ),
    );
  }
}
