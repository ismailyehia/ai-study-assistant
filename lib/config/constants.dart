/// App-wide constants and configuration
class AppConstants {
  AppConstants._();

  // ── App Info ──
  static const String appName = 'AI Study Coach';
  static const String appTagline = 'Study Smarter with AI';
  static const String appVersion = '1.0.0';

  // ── Supabase Config ──
  static const String supabaseUrl = 'https://vxqaazyepwpmqlchjldv.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZ4cWFhenllcHdwbXFsY2hqbGR2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc0NjY0OTYsImV4cCI6MjA5MzA0MjQ5Nn0.1hkmiL4Ct5Z6sIjghQntrYnackckLdMRSmvZMNfbDGg';

  // ── AI Config ──
  static const String openAiApiKey = 'YOUR_OPENAI_API_KEY';
  static const String openAiModel = 'gpt-4o-mini';
  
  // Replace these with your actual keys
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';
  static const String groqApiKey = 'YOUR_GROQ_API_KEY';
  static const String huggingFaceApiKey = 'YOUR_HUGGINGFACE_API_KEY';

  // ── Storage Buckets ──
  static const String documentsBucket = 'documents';
  static const String avatarsBucket = 'avatars';

  // ── Plan Limits ──
  static const int freePlanDailyCredits = 10;
  static const int premiumPlanDailyCredits = 100;

  // ── Summary Types ──
  static const String summaryShort = 'short';
  static const String summaryMedium = 'medium';
  static const String summaryDetailed = 'detailed';

  // ── Quiz Settings ──
  static const int defaultQuizQuestions = 10;
  static const int minQuizQuestions = 5;
  static const int maxQuizQuestions = 25;

  // ── Chat Settings ──
  static const int maxChatHistory = 50;

  // ── Animation Durations ──
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 350);
  static const Duration slowAnimation = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(seconds: 3);

  // ── Shared Preferences Keys ──
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyThemeMode = 'theme_mode';
  static const String keyUserId = 'user_id';

  // ── AI Prompts ──
  static const String summaryPromptShort = '''
Summarize the following text in 3-5 bullet points. Be concise and capture the key ideas:

{text}
''';

  static const String summaryPromptMedium = '''
Provide a medium-length summary of the following text. Include:
- Main topic and purpose
- Key points (5-8 bullet points)
- Important details and examples

{text}
''';

  static const String summaryPromptDetailed = '''
Provide a comprehensive, detailed summary of the following text. Include:
- Overview and main topic
- All key points organized with headings
- Important details, examples, and explanations
- Key terms and definitions
- Conclusion or key takeaways

{text}
''';

  static const String quizPromptMCQ = '''
Generate {count} multiple-choice quiz questions from the following text. For each question, provide:
- The question text
- 4 multiple choice options
- The correct answer index (0-3)
- A brief explanation

Return the response as a valid JSON array with this structure:
[
  {
    "question": "Question text here?",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correctAnswer": 0,
    "explanation": "Explanation here"
  }
]

Text:
{text}
''';

  static const String quizPromptTF = '''
Generate {count} True/False quiz questions from the following text. For each question, provide:
- The question text
- 2 options: ["True", "False"] (or equivalent in the document language)
- The correct answer index (0 for True, 1 for False)
- A brief explanation

Return the response as a valid JSON array with this structure:
[
  {
    "question": "Question text here?",
    "options": ["True", "False"],
    "correctAnswer": 0,
    "explanation": "Explanation here"
  }
]

Text:
{text}
''';

  static const String quizPromptEssay = '''
Generate {count} short-answer/essay questions from the following text. For each question, provide:
- The question text
- An empty options list: []
- Correct answer index: -1
- A detailed model answer as the explanation

Return the response as a valid JSON array with this structure:
[
  {
    "question": "Question text here?",
    "options": [],
    "correctAnswer": -1,
    "explanation": "Detailed model answer here"
  }
]

Text:
{text}
''';

  static const String chatSystemPrompt = '''
You are an AI study assistant helping a student understand their study material. 
You have access to the following document content. Answer questions about it accurately, 
clearly, and helpfully. If the question is not related to the document, politely let the 
user know and try to redirect them to the document content.

Document content:
{text}
''';

  static const String explainSimplePrompt = '''
Explain the following text in very simple language that a 10-year-old could understand. 
Use everyday examples and analogies. Avoid technical jargon.

{text}
''';
}
