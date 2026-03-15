/// api_keys.dart
/// ─────────────────────────────────────────────────────────────────────────
/// Central place to store your AI API key.
/// Change ONLY this file when updating your key.
///
/// HOW TO GET YOUR FREE GROQ API KEY:
/// ────────────────────────────────────
/// 1. Go to https://console.groq.com
/// 2. Sign up / Log in with Google (completely free, no credit card)
/// 3. Click "API Keys" in the left sidebar
/// 4. Click "Create API Key"
/// 5. Name it "MindDesk AI" → Copy the key (starts with gsk_...)
/// 6. Paste the key below, replacing YOUR_GROQ_API_KEY_HERE
///
/// ⚠️  IMPORTANT: Never share this file or commit it to public GitHub.
///     Add api_keys.dart to your .gitignore for security.

class ApiKeys {
  ApiKeys._(); // Prevent instantiation

  /// Your Groq API key.
  /// Get it free at: https://console.groq.com → API Keys
  static const String groqApiKey = 'Groq API key';
}
