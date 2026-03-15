/// note_editor_screen.dart
/// Full-featured note editor with AI summarization support.
/// Supports create/edit mode, optional image attachment, and AI summary display.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../providers/auth_provider.dart';
import '../../providers/note_provider.dart';
import '../../services/ai_service.dart';
import '../../models/note_model.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/chat_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/api_keys.dart';
import '../../core/utils/app_utils.dart';
import '../widgets/loading_button.dart';

class NoteEditorScreen extends StatefulWidget {
  final NoteModel? existingNote;

  const NoteEditorScreen({super.key, this.existingNote});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isSaving = false;
  bool get _isEditing => widget.existingNote != null;

  // AI summary state
  String? _aiSummary;

  // Image state
  File? _selectedImage;
  String? _existingImageUrl;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleController.text = widget.existingNote!.title;
      _contentController.text = widget.existingNote!.content;
      _aiSummary = widget.existingNote!.summary;
      _existingImageUrl = widget.existingNote!.imageUrl;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // ─── Save Note ────────────────────────────────────────────────────────
  Future<void> _saveNote() async {
    if (_titleController.text.trim().isEmpty) {
      AppUtils.showErrorSnackBar(context, 'Please enter a title');
      return;
    }
    if (_contentController.text.trim().isEmpty) {
      AppUtils.showErrorSnackBar(context, 'Please write some content');
      return;
    }

    setState(() => _isSaving = true);
    final noteProvider = context.read<NoteProvider>();
    final userId = context.read<AuthProvider>().user!.uid;

    try {
      // Upload image to Firebase Storage if a new image was selected
      String? imageUrl = _existingImageUrl;
      if (_selectedImage != null) {
        imageUrl = await _uploadImage(userId);
      }

      if (_isEditing) {
        await noteProvider.updateNote(
          widget.existingNote!.id,
          _titleController.text.trim(),
          _contentController.text.trim(),
          imageUrl: imageUrl,
        );
        if (mounted) AppUtils.showSuccessSnackBar(context, 'Note updated!');
      } else {
        await noteProvider.addNote(
          userId: userId,
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          imageUrl: imageUrl,
        );
        if (mounted) AppUtils.showSuccessSnackBar(context, 'Note saved!');
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) AppUtils.showErrorSnackBar(context, 'Failed to save note');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ─── Upload Image to Firebase Storage ────────────────────────────────
  Future<String?> _uploadImage(String userId) async {
    if (_selectedImage == null) return null;
    final ref = FirebaseStorage.instance
        .ref()
        .child('note_images')
        .child(userId)
        .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

    await ref.putFile(_selectedImage!);
    return await ref.getDownloadURL();
  }

  // ─── Pick Image ───────────────────────────────────────────────────────
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  // ─── AI Summarize ─────────────────────────────────────────────────────
  Future<void> _summarizeWithAI() async {
    if (_contentController.text.trim().isEmpty) {
      AppUtils.showErrorSnackBar(context, 'Write some content first!');
      return;
    }

    // Uses the centralized Groq API key from api_keys.dart
    final aiService = AiService(apiKey: ApiKeys.groqApiKey);
    final noteProvider = context.read<NoteProvider>();

    // If note is already saved, update it; else summarize in-memory
    if (_isEditing) {
      final summary = await noteProvider.summarizeNote(
        noteId: widget.existingNote!.id,
        content: _contentController.text.trim(),
        aiService: aiService,
      );
      if (summary != null && mounted) {
        setState(() => _aiSummary = summary);
        AppUtils.showSuccessSnackBar(context, 'Summary generated!');
      }
    } else {
      // For new notes, summarize without saving to Firestore yet
      try {
        final summary =
            await aiService.summarizeNote(_contentController.text.trim());
        if (mounted) {
          setState(() => _aiSummary = summary);
          AppUtils.showSuccessSnackBar(context, 'Summary generated!');
        }
      } catch (e) {
        if (mounted) {
          AppUtils.showErrorSnackBar(context, e.toString());
        }
      }
    }
  }

  // ─── AI Flashcards ────────────────────────────────────────────────────
  Future<void> _generateFlashcards() async {
    if (_contentController.text.trim().isEmpty) {
      AppUtils.showErrorSnackBar(context, 'Write some content first!');
      return;
    }

    final flashProvider = context.read<FlashcardProvider>();
    final userId = context.read<AuthProvider>().user!.uid;
    final aiService = AiService(apiKey: ApiKeys.groqApiKey);

    try {
      final count = await flashProvider.generateFlashcardsFromNote(
        userId: userId,
        noteContent: _contentController.text.trim(),
        aiService: aiService,
        sourceNoteId: widget.existingNote?.id ?? 'temp_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (mounted && count > 0) {
        AppUtils.showSuccessSnackBar(context, 'Success! $count study cards created 🧠');
      }
    } catch (e) {
      if (mounted) AppUtils.showErrorSnackBar(context, 'Flashcard generation failed');
    }
  }

  // ─── Chat with AI (Contextual) ───────────────────────────────────────
  void _chatWithNote() {
    if (_contentController.text.trim().isEmpty) {
      AppUtils.showErrorSnackBar(context, 'Write some content first!');
      return;
    }
    // Deep link to Chat with note context
    // This is a "Killer Feature": Context-aware AI assistant
    final initialPrompt = "I'm studying these notes: \"${_titleController.text}\". Content: \"${_contentController.text}\". Can you explain the main concepts or help me quiz myself on this?";
    
    // We navigate to MainScreen (which has the Chat tab)
    // and pass the context via ChatProvider
    context.read<ChatProvider>().setInitialPrompt(initialPrompt);
    
    // Switch to Chat Tab (index 4)
    Navigator.pop(context); // Close editor
    // We assume the user came from Dashboard or Notes. 
    // To switch tabs, we can use a callback or global navigation.
    // For now, simpler: Nav to chat directly if possible or just pop.
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final noteProvider = context.watch<NoteProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Note' : 'New Note'),
        actions: [
          // Summarize with AI button
          TextButton.icon(
            onPressed: noteProvider.isSummarizing ? null : _summarizeWithAI,
            icon: noteProvider.isSummarizing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Text('Summarize'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Title Field ──────────────────────────────────────────
            TextField(
              controller: _titleController,
              style: theme.textTheme.headlineMedium?.copyWith(fontSize: 22),
              decoration: InputDecoration(
                hintText: 'Note Title',
                hintStyle: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 22,
                  color: AppColors.textSecondaryLight,
                ),
                border: InputBorder.none,
                filled: false,
              ),
              textCapitalization: TextCapitalization.sentences,
            ),

            Divider(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),

            // ── Content Field ────────────────────────────────────────
            TextField(
              controller: _contentController,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.7,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                hintText: 'Start writing your notes here...',
                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
                border: InputBorder.none,
                filled: false,
              ),
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
            ),

            // ── Attached Image Preview ────────────────────────────────
            if (_selectedImage != null) ...[
              const SizedBox(height: 16),
              _buildImageSection(isDark),
            ] else if (_existingImageUrl != null) ...[
              const SizedBox(height: 16),
              _buildNetworkImageSection(isDark),
            ],

            // ── AI Study Hub (The "Powerful Learning Cycle") ───────────
            const SizedBox(height: 24),
            _buildStudyHub(theme, isDark),

            // ── AI Summary Section ────────────────────────────────────
            if (_aiSummary != null) ...[
              const SizedBox(height: 24),
              _buildAISummarySection(theme, isDark),
            ],

            const SizedBox(height: 32),

            // ── Action Buttons ─────────────────────────────────────────
            Row(
              children: [
                // Attach image button
                OutlinedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image_outlined, size: 18),
                  label: const Text('Image'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Save button
                Expanded(
                  child: LoadingButton(
                    label: _isEditing ? 'Update Note' : 'Save Note',
                    isLoading: _isSaving,
                    onPressed: _saveNote,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ─── AI Study Hub ─────────────────────────────────────────────────────
  Widget _buildStudyHub(ThemeData theme, bool isDark) {
    final flashProvider = context.watch<FlashcardProvider>();
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Colors.blue, Colors.purple]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.school_rounded, color: Colors.blue, size: 20),
                const SizedBox(width: 10),
                Text('Smart Study Hub', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StudyAction(
                    icon: Icons.style_rounded,
                    label: flashProvider.isGenerating ? 'Creating...' : 'Gen Cards',
                    color: Colors.blue,
                    onTap: flashProvider.isGenerating ? null : _generateFlashcards,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StudyAction(
                    icon: Icons.auto_awesome_rounded,
                    label: 'AI Summary',
                    color: Colors.purple,
                    onTap: _summarizeWithAI,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StudyAction(
                    icon: Icons.forum_rounded,
                    label: 'Chat AI',
                    color: Colors.indigo,
                    onTap: _chatWithNote,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Local Image Preview ──────────────────────────────────────────────
  Widget _buildImageSection(bool isDark) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            _selectedImage!,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: () => setState(() => _selectedImage = null),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Remote Image from Firebase Storage ──────────────────────────────
  Widget _buildNetworkImageSection(bool isDark) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            _existingImageUrl!,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: () => setState(() => _existingImageUrl = null),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  // ─── AI Summary Display ───────────────────────────────────────────────
  Widget _buildAISummarySection(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_rounded, color: AppColors.primary, size: 16),
              const SizedBox(width: 8),
              const Text('AI Insights', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                onPressed: () => setState(() => _aiSummary = null),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_aiSummary ?? '', style: const TextStyle(fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }
}

class _StudyAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _StudyAction({required this.icon, required this.label, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
