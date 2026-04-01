class AppConstants {
  AppConstants._();

  // SharedPreferences keys
  static const String aiProvider = 'ai_provider';
  static const String claudeApiKey = 'claude_api_key';
  static const String openaiApiKey = 'openai_api_key';
  static const String uzbekvoiceApiKey = 'uzbekvoice_api_key';
  static const String yandexIamToken = 'yandex_iam_token';
  static const String yandexFolderId = 'yandex_folder_id';
  static const String themeMode = 'theme_mode';
  static const String onboardingDone = 'onboarding_done';

  // AI providers
  static const String providerClaude = 'claude';
  static const String providerOpenAI = 'openai';

  // Reminder categories
  static const String categoryWork = 'work';
  static const String categoryHealth = 'health';
  static const String categoryPersonal = 'personal';

  // Repeat types
  static const String repeatDaily = 'daily';
  static const String repeatWeekly = 'weekly';

  // API endpoints
  static const String uzbekVoiceSttUrl = 'https://uzbekvoice.ai/api/v1/stt';
  static const String yandexTtsUrl =
      'https://tts.api.cloud.yandex.net/speech/v1/tts:synthesize';
  static const String claudeApiUrl = 'https://api.anthropic.com/v1/messages';
  static const String openaiApiUrl =
      'https://api.openai.com/v1/chat/completions';

  // Claude model
  static const String claudeModel = 'claude-haiku-20240307';
  static const String openaiModel = 'gpt-4o-mini';

  // Notification
  static const int notificationChannelId = 1;
  static const String notificationChannelName = 'Reminders';
  static const String notificationChannelDesc = 'Kotiba AI reminder notifications';
  static const String pendingAckPrefix = 'pending_ack_';
  static const int ackTimeoutSeconds = 120;

  // Theme values
  static const String themeLight = 'light';
  static const String themeDark = 'dark';

  // AI prompt template
  static const String aiPromptTemplate =
      'Foydalanuvchi o\'zbek tilida eslatma aytdi: "{text}"\n'
      'JSON formatda qaytargin:\n'
      '{ "title": "...", "category": "work|health|personal", "suggestedHour": 18, "suggestedMinute": 0 }\n'
      'Faqat JSON, boshqa narsa yo\'q.';
}
