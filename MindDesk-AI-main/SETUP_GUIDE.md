# MindDesk AI — Firebase & OpenAI Setup Guide

## Step 1 — Flutter Setup

```bash
# Navigate into the project
cd minddesk_ai

# Get all packages
flutter pub get

# Verify setup
flutter doctor
```

---

## Step 2 — Firebase Setup

### 2.1 Create Firebase Project
1. Go to [https://console.firebase.google.com](https://console.firebase.google.com)
2. Click **"Add project"**
3. Name it: `MindDesk AI`
4. Disable Google Analytics (optional for demo)

### 2.2 Enable Authentication
1. Go to **Authentication** → **Sign-in method**
2. Enable **Email/Password**

### 2.3 Create Firestore Database
1. Go to **Firestore Database** → **Create database**
2. Choose **Production mode**
3. Select a region close to you (e.g., `us-east1` or `asia-south1`)

### 2.4 Enable Firebase Storage
1. Go to **Storage** → **Get started**
2. Accept default rules (we'll customize them)

### 2.5 Register Your Android App
1. Go to **Project Overview** → **Add app** → Android icon
2. Package name: `com.minddesk.minddesk_ai`
3. App nickname: `MindDesk AI`
4. Click **Register app**
5. **Download `google-services.json`**
6. Place it at: `android/app/google-services.json`

### 2.6 Copy Firestore Security Rules
Go to **Firestore** → **Rules** tab and paste:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /tasks/{taskId} {
      allow read, write: if request.auth != null && 
                            resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
                       request.resource.data.userId == request.auth.uid;
    }
    match /notes/{noteId} {
      allow read, write: if request.auth != null && 
                            resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
                       request.resource.data.userId == request.auth.uid;
    }
    match /flashcards/{cardId} {
      allow read, write: if request.auth != null && 
                            resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
                       request.resource.data.userId == request.auth.uid;
    }
    match /chats/{chatId} {
      allow read, write: if request.auth != null && 
                            resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
                       request.resource.data.userId == request.auth.uid;
    }
  }
}
```

---

## Step 3 — OpenAI API Key Setup

1. Go to [https://platform.openai.com](https://platform.openai.com)
2. Create an account and go to **API Keys**
3. Click **"Create new secret key"**
4. Copy the key

### 3.1 Add your key to the app

Search for `YOUR_OPENAI_API_KEY` in:
- `lib/features/notes/note_editor_screen.dart`
- `lib/features/flashcards/flashcard_screen.dart`
- `lib/features/ai_assistant/ai_chat_screen.dart`

Replace `YOUR_OPENAI_API_KEY` with your actual key in all 3 files.

> ⚠️ **For production**: Use Firebase Remote Config or a backend proxy to store API keys securely. Never expose keys in production apps.

---

## Step 4 — Run the App

```bash
# Connect your Android device or start an emulator
flutter run
```

---

## Modules Overview

| Module | Description |
|--------|-------------|
| Authentication | Email/password login, signup, password reset |
| Dashboard | Overview of tasks, notes, flashcard progress |
| Tasks | Create/edit/delete tasks with priority & deadline |
| Notes | Rich note editor with AI summarization |
| Flashcards | Swipeable cards with AI generation from notes |
| AI Chat | ChatGPT-style academic assistant |

---

## Firestore Database Structure

```
users/
  {userId}/
    name: string
    email: string
    createdAt: number

tasks/
  {taskId}/
    userId: string
    title: string
    description: string
    deadline: number
    priority: "Low" | "Medium" | "High"
    status: "To Do" | "In Progress" | "Completed"
    createdAt: number

notes/
  {noteId}/
    userId: string
    title: string
    content: string
    summary: string (AI-generated)
    imageUrl: string (Firebase Storage URL)
    createdAt: number
    updatedAt: number

flashcards/
  {cardId}/
    userId: string
    question: string
    answer: string
    sourceNoteId: string
    isKnown: boolean
    createdAt: number

chats/
  {chatId}/
    userId: string
    message: string
    response: string
    timestamp: number
```
