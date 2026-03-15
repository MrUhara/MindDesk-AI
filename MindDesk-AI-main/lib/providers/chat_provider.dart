/// chat_provider.dart
/// State management for the AI Assistant chat module using Provider.
/// Manages both live UI messages and persistent Firestore history.

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';
import '../services/local_db_service.dart';
import '../services/ai_service.dart';
import '../models/chat_model.dart';
import '../models/flashcard_model.dart';
import '../models/task_model.dart';
import '../models/note_model.dart';
import '../models/learning_log_model.dart';
import '../core/constants/app_constants.dart';

/// Represents a single message in the chat UI with a sender type
class ChatMessage {
  final String text;
  final bool isUser; // true = user bubble, false = AI bubble
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class ChatProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // ─── State ────────────────────────────────────────────────────────────
  /// In-memory list of messages for the current session's UI
  List<ChatMessage> _messages = [];

  bool _isLoading = false;   // True while waiting for AI response
  bool _isTyping = false;    // Typing indicator state
  String? _error;
  StreamSubscription? _subscription;

  /// Holds a prompt passed from other screens (e.g. "Chat about this note")
  String? _pendingInitialPrompt;

  /// Holds the title of the document being discussed
  String? _pendingSourceTitle;

  /// Holds a requested tab index for global navigation (e.g. jump to AI Chat)
  int? _requestTabIndex;

  // ─── Getters ──────────────────────────────────────────────────────────
  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isTyping => _isTyping;
  String? get error => _error;
  String? get pendingInitialPrompt => _pendingInitialPrompt;
  String? get pendingSourceTitle => _pendingSourceTitle;
  int? get requestTabIndex => _requestTabIndex;

  void setInitialPrompt(String prompt, {int? jumpToTab, String? sourceTitle}) {
    _pendingInitialPrompt = prompt;
    _pendingSourceTitle = sourceTitle;
    if (jumpToTab != null) {
      _requestTabIndex = jumpToTab;
    }
    notifyListeners();
  }

  void clearTabRequest() {
    _requestTabIndex = null;
  }

  void clearInitialPrompt() {
    _pendingInitialPrompt = null;
    _pendingSourceTitle = null;
    notifyListeners();
  }

  // ─── Load Chat History from Firestore ─────────────────────────────────
  /// Called when the chat screen opens. Loads prior conversation from Firestore.
  void loadChatHistory(String userId) {
    _subscription?.cancel();
    _subscription = _firestoreService.getChatHistory(userId).listen((chats) {
      // Rebuild the UI message list from Firestore data
      _messages = [];
      for (final chat in chats) {
        _messages.add(ChatMessage(
          text: chat.message,
          isUser: true,
          timestamp: chat.timestamp,
        ));
        _messages.add(ChatMessage(
          text: chat.response,
          isUser: false,
          timestamp: chat.timestamp,
        ));
      }
      notifyListeners();
    });
  }

  /// Cancels subscriptions and clears messages. Called on logout.
  void clearData() {
    _subscription?.cancel();
    _subscription = null;
    _messages = [];
    _error = null;
    notifyListeners();
  }

  // ─── Send Message ─────────────────────────────────────────────────────
  /// Sends the user's message to the AI, displays both messages in UI,
  /// and persists the exchange to Firestore.
  Future<void> sendMessage({
    required String userId,
    required String message,
    required AiService aiService,
    String? sourceTitle,
  }) async {
    if (message.trim().isEmpty) return;

    // Add user's message to UI immediately (optimistic update)
    final userMessage = ChatMessage(
      text: message.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);
    _isTyping = true;
    notifyListeners();

    try {
      // Build conversation history for context (max last 10 messages)
      final history = _getConversationHistory();

      // 1. SEARCH FOR PDF CONTEXT (RAG ROOT - using Local DB)
      final contextChunks = await LocalDbService.instance.searchContext(userId, message.trim());
      String enrichedMessage = message.trim();
      String contextText = "";
      String contextSource = "GENERAL";
      
      if (contextChunks.isNotEmpty) {
        contextSource = "PDF";
        // Build readable context with source info and page references
        contextText = contextChunks.map((c) => 
          "[Source: ${sourceTitle ?? 'Study Document'}, Page: ${c.pageNumber}]\n${c.text}"
        ).take(3).join('\n\n---\n\n');

        enrichedMessage = "${AppConstants.ragPrompt}\n$contextText\n\nQuestion: ${message.trim()}";
        debugPrint('RAG: Found ${contextChunks.length} chunks. Using top 3.');
      }

      // 1b. DETECT SPECIAL INTENTS (More flexible matching)
      final msgLower = message.toLowerCase();
      
      final isFlashcardRequest = msgLower.contains('flashcard') || 
                                msgLower.contains('create card');
      
      final isTaskRequest = msgLower.contains('task plan') || 
                            msgLower.contains('study plan') ||
                            msgLower.contains('create tasks') ||
                            msgLower.contains('prepare tasks') ||
                            (msgLower.contains('create') && msgLower.contains('task'));

      final isNoteRequest = msgLower.contains('save as note') || 
                            msgLower.contains('add to note') ||
                            msgLower.contains('create note') ||
                            msgLower.contains('save this as note') ||
                            msgLower.contains('save note') ||
                            (msgLower.contains('save') && msgLower.contains('note'));
      
      String response;
      if (isFlashcardRequest && contextText.isNotEmpty) {
        // ... existing flashcard logic ...
        final pairs = await aiService.generateFlashcards(contextText);
        
        if (pairs.isNotEmpty) {
          final flashcards = pairs.map((p) => FlashcardModel(
            id: '', 
            userId: userId, 
            question: p['question']!, 
            answer: p['answer']!, 
            createdAt: DateTime.now()
          )).toList();
          
          await _firestoreService.addFlashcardsBatch(flashcards);
          response = "I've generated ${pairs.length} flashcards based on the document content and saved them to your deck! 📚\n\n"
                    "Example: \"${pairs[0]['question']}\"";
        } else {
          response = "I couldn't identify enough clear concepts to make flashcards from that section. Try asking about a different part!";
        }
      } else if (isTaskRequest) {
        // Generate a task plan
        final tasksData = await aiService.generateTaskPlan(contextText.isNotEmpty ? contextText : message);
        if (tasksData.isNotEmpty) {
          for (final t in tasksData) {
            await _firestoreService.addTask(TaskModel(
              id: '',
              userId: userId,
              title: t['title']!,
              description: t['description']!,
              createdAt: DateTime.now(),
            ));
          }
          response = "I've analyzed your request and created ${tasksData.length} tasks in your Tasks section to help you stay organized! 📅";
        } else {
          response = "I couldn't extract specific tasks from that. Try being more specific about what you want to achieve.";
        }
      } else if (isNoteRequest) {
        // Generate a summary note from history (Excluding the current "save" request)
        final noteHistory = _messages
            .where((m) => !m.text.toLowerCase().contains('note') || m.isUser == false)
            .map((msg) => {
              'role': msg.isUser ? 'user' : 'assistant',
              'content': msg.text,
            }).toList();
        
        if (noteHistory.length < 2) {
          response = "I don't have enough conversation history to create a note yet. Let's study something first! 📖";
        } else {
          final noteData = await aiService.generateChatNote(noteHistory);
          if (noteData['content']!.isNotEmpty) {
            await _firestoreService.addNote(NoteModel(
              id: '',
              userId: userId,
              title: noteData['title']!,
              content: noteData['content']!,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ));
            response = "I've summarized our conversation into a formal note titled \"${noteData['title']}\" and added it to your Notes! 📝\n\n"
                      "You can view it anytime in the **Notes** tab to review what we've covered.";
          } else {
            response = "I couldn't generate a note from the current conversation. Try explaining more concepts first!";
          }
        }
      } else {
        // 2. Regular Chat with AI
        response = await aiService.chatWithAI(
          userMessage: enrichedMessage,
          conversationHistory: history,
        );
      }

      // 3. Add AI response to UI
      final aiMessage = ChatMessage(
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
      );
      _messages.add(aiMessage);

      // 4. Persist to Firestore
      final chatModel = ChatModel(
        id: '',
        userId: userId,
        message: message.trim(),
        response: response,
        timestamp: DateTime.now(),
        contextSource: contextSource,
        sourceDocument: sourceTitle,
      );
      await _firestoreService.saveChatMessage(chatModel);

      // 5. Log activity
      await _firestoreService.logActivity(LearningLogModel(
        id: '',
        userId: userId,
        topic: message.trim().length > 30 ? '${message.trim().substring(0, 27)}...' : message.trim(),
        source: 'AI_CHAT',
        createdAt: DateTime.now(),
      ));
    } catch (e) {
      _error = e.toString();
      // Add error message to chat UI
      _messages.add(ChatMessage(
        text: '⚠️ ${e.toString()}',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }

  // ─── Clear Chat ───────────────────────────────────────────────────────
  Future<void> clearChat(String userId) async {
    _messages.clear();
    notifyListeners();
    await _firestoreService.clearChatHistory(userId);
  }

  // ─── Conversation History Builder ─────────────────────────────────────
  /// Extracts the last 10 messages as OpenAI-formatted context.
  List<Map<String, String>> _getConversationHistory() {
    // Take last 10 messages for context (to avoid token overflow)
    final recentMessages = _messages.length > 10
        ? _messages.sublist(_messages.length - 10)
        : _messages;

    return recentMessages.map((msg) => {
      'role': msg.isUser ? 'user' : 'assistant',
      'content': msg.text,
    }).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
