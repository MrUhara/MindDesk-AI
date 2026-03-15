/// app_constants.dart
/// Global constants used throughout the MindDesk AI app.
/// Centralizes magic strings, route names, etc.

class AppConstants {
  AppConstants._();

  // ─── App Info ────────────────────────────────────────────────────────────
  static const String appName = 'MindDesk AI';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Your AI-powered study companion';

  // ─── Route Names ─────────────────────────────────────────────────────────
  static const String routeSplash = '/';
  static const String routeOnboarding = '/onboarding';
  static const String routeLogin = '/login';
  static const String routeSignup = '/signup';
  static const String routeForgotPassword = '/forgot-password';
  static const String routeMain = '/main';
  static const String routeAddTask = '/add-task';
  static const String routeNoteEditor = '/note-editor';
  static const String routeFlashcard = '/flashcard';
  static const String routeLibrary = '/library';
  static const String routePdfViewer = '/pdf-viewer';
  static const String routeLearningTracker = '/learning-tracker';

  // ─── Firestore Collection Names ──────────────────────────────────────────
  static const String colUsers = 'users';
  static const String colTasks = 'tasks';
  static const String colNotes = 'notes';
  static const String colFlashcards = 'flashcards';
  static const String colChats = 'chats';
  static const String colPdfs = 'pdf_documents';
  static const String colPdfChunks = 'pdf_chunks';
  static const String colLearningLogs = 'learning_logs';

  // ─── Task Priority ───────────────────────────────────────────────────────
  static const String priorityLow = 'Low';
  static const String priorityMedium = 'Medium';
  static const String priorityHigh = 'High';

  // ─── Task Status ─────────────────────────────────────────────────────────
  static const String statusTodo = 'To Do';
  static const String statusInProgress = 'In Progress';
  static const String statusCompleted = 'Completed';

  // ─── AI API Settings ─────────────────────────────────────────────────────
  /// Using Groq's free OpenAI-compatible API.
  /// Sign up free at: https://console.groq.com → API Keys
  /// Replace the API key in ai_chat_screen.dart, note_editor_screen.dart,
  /// and flashcard_screen.dart with your Groq key.
  //
  // To switch back to OpenAI (paid), use:
  //   openAiApiUrl = 'https://api.openai.com/v1/chat/completions'
  //   openAiModel  = 'gpt-3.5-turbo'
  static const String openAiApiUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String openAiModel = 'llama-3.1-8b-instant'; // Free & fast on Groq

  // ─── AI Prompts ───────────────────────────────────────────────────────────
  /// System prompt for the AI academic assistant
  static const String aiSystemPrompt =
      'You are MindDesk AI, a highly structured academic tutor. '
      'Your goal is to help students learn using a "Tutor Style" which includes: '
      '1. Clear Explanations. 2. Key Points in bullet points. 3. Practical Examples where applicable. '
      'If the user asks for flashcards, generate them ONLY using the provided document context. '
      'Always be encouraging yet strictly focused on the provided study material.';

  /// Prompt template for note summarization
  static const String summarizePrompt =
      'Please summarize the following notes using professional tutor styling. '
      'Use 3-5 bullet points and highlight the most critical academic concepts:\n\n';

  /// Prompt template for flashcard generation
  static const String flashcardPrompt =
      'Generate 5-8 question-answer flashcard pairs ONLY using the information provided in the text below. '
      'STRICT RULE: Do not add any external knowledge or facts not found in the text. '
      'Format your response EXACTLY as a JSON array where each entry has "question" (Q:) and "answer" (A:) style content.\n'
      'Example: [{"question": "Q: What is AI?", "answer": "A: AI is..."}, ...]\n\n'
      'Text:\n';

  /// Prompt for RAG Context
  static const String ragPrompt = 
      'You are MindDesk AI, having direct access to the student\'s uploaded PDF document. '
      'Answer the user\'s question using ONLY the following document context. '
      'If the user asks to summarize the PDF or document, use this context to provide a concise academic overview. '
      'Start your response with "Based on your study material:" to show you are reading the file.\n\n'
      'Context:\n';

  /// Prompt template for task plan generation
  static const String taskPlanPrompt =
      'Based on the study conversation or document below, prepare a structured study plan or task list. '
      'Format your response EXACTLY as a JSON array of tasks where each entry has: '
      '"title" (Short, action-oriented), "description" (Clear sub-tasks or goal). '
      'Example: [{"title": "Learn Neural Networks", "description": "Read basics of backpropagation and hidden layers."}, ...]\n\n'
      'Context:\n';

  /// Prompt template for chat-to-note summary
  static const String chatNotePrompt =
      'Transform the following chat conversation into a formal academic study note.\n'
      'STRICT RULE: The "content" field MUST use these sections:\n'
      '### Overview\n(Brief summary of what was discussed)\n\n'
      '### Key Concepts\n(Bulleted list of core terms)\n\n'
      '### Important Points\n(Detailed explanation of concepts discussed)\n\n'
      '### Next Steps\n(Recommendations for further study)\n\n'
      'Format your response as a JSON object with "title" and "content".\n'
      'History:\n';

  // ─── UI Constants ────────────────────────────────────────────────────────
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXL = 24.0;
}
