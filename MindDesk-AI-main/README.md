# MindDesk AI: Your Agentic Study Companion 🧠🚀

**MindDesk AI** is an advanced AI-powered learning management platform designed for the modern student. It moves beyond simple chat by combining **Retrieval-Augmented Generation (RAG)** with **Agentic AI** to not just answer questions, but to actively manage your studies.

Built for a Final Year University Project, this app demonstrates the integration of high-performance LLMs (Llama 3 via Groq) with a mobile-first Flutter ecosystem.

---

## 🌟 Key Features

### 1. **Personalized AI Tutor (RAG Pipeline) 📚**
*   **Knowledge Extraction**: Upload your lecture PDFs, textbooks, or research papers.
*   **Context-Aware Chat**: The AI Assistant reads your specific documents to answer questions accurately, providing page references and source-based explanations.
*   **Powered by Groq**: Experiences near-instant response times using Llama 3 models.

### 2. **Agentic Actions (Automated Workflows) ⚡**
The AI doesn't just talk; it performs tasks within the system:
*   **Auto-Note Creation**: Ask the AI to *"Save this as a note,"* and it converts your chat history into a perfectly structured academic study note in your library.
*   **Auto-Flashcards**: Generate a deck of question-answer pairs directly from document concepts with one tap.
*   **Auto-Study Plans**: The AI can analyze a topic and automatically populate your **Tasks** tab with a high-impact study schedule.

### 3. **Smart Learning Suite 🛠️**
*   **Library Management**: Organize all your study materials in one place.
*   **Learning Analytics**: Track your study streaks, total "Insights" gained, and AI interactions via a beautiful dashboard.
*   **Flashcard System**: Master difficult concepts using a focused study mode.
*   **Task Mastery**: A dedicated productivity tracker for your academic deadlines.

---

## 🛠️ Technical Stack

*   **Frontend**: Flutter (Mobile)
*   **State Management**: Provider
*   **Backend**: Firebase (Authentication, Firestore, Storage)
*   **Local Database**: Sqflite (for high-speed local caching/indexing)
*   **AI Engine**: Groq API (Llama 3 - 8B/70B)
*   **PDF Processing**: Syncfusion Flutter PDF for text extraction and chunking.

---

## 🚀 Getting Started

### Prerequisites
*   Flutter SDK (Latest stable version)
*   Firebase Project (Android/iOS apps registered)
*   Groq API Key (Get one free at [console.groq.com](https://console.groq.com))

### Installation
1.  **Clone the Repo**:
    ```bash
    git clone https://github.com/yourusername/minddesk_ai.git
    cd minddesk_ai
    ```
2.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Configure API Keys**:
    Open `lib/core/constants/app_constants.dart` and add your keys or use environment variables.
4.  **Run the App**:
    ```bash
    flutter run
    ```

---

## 📂 Project Structure

```text
lib/
├── core/          # Theme, Constants, and App Utilities
├── models/        # Data Structures (User, Task, Note, PDF, etc.)
├── services/      # AI API, Firebase, and Local DB Logic
├── providers/     # State management (ChangeNotifier)
└── features/      # Feature-based UI Modules
    ├── ai_assistant/  # The core RAG Chat logic
    ├── library/       # PDF management & Extraction
    ├── tasks/         # Productivity tools
    ├── notes/         # Content archiver
    └── dashboard/     # Learning Analytics
```

---

## 🎯 How to Use (The Study Loop)

1.  **Upload**: Add your PDF lecture notes in the **Library** tab.
2.  **Inquire**: Ask MindDesk AI specific questions about the material.
3.  **Generate**: Tap the **"Create Flashcards"** or **"Study Plan"** chips to let the AI build your study materials.
4.  **Archive**: Tell the AI to *"Save as note"* to keep a permanent record of what you learned.
5.  **Review**: Check your **Analytics** to see your progress!

---

## 👩‍💻 Developed By
**[Your Name/Team Name]**
*Final Year Project — Computer Science*
