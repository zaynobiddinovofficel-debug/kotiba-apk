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
  static const String authToken = 'auth_token';
  static const String authRefreshToken = 'auth_refresh_token';
  static const String authUserName = 'auth_user_name';
  static const String authUserEmail = 'auth_user_email';
  static const String briefingHour = 'briefing_hour';
  static const String eveningSummaryHour = 'evening_summary_hour';
  static const String reminderTaskLinks = 'reminder_task_links';
  static const String morningDigestTitle = 'morning_digest_title';
  static const String morningDigestBody = 'morning_digest_body';
  static const String eveningDigestTitle = 'evening_digest_title';
  static const String eveningDigestBody = 'evening_digest_body';
  static const String pendingVoicePromptTitle = 'pending_voice_prompt_title';
  static const String pendingVoicePromptBody = 'pending_voice_prompt_body';
  static const String homeGreetingDate = 'home_greeting_date';

  // AI providers
  static const String providerClaude = 'claude';
  static const String providerOpenAI = 'openai';

  // Reminder categories
  static const String categoryWork = 'work';
  static const String categoryHealth = 'health';
  static const String categoryPersonal = 'personal';

  // Repeat types
  static const String repeatNone = 'none';
  static const String repeatDaily = 'daily';
  static const String repeatWeekly = 'weekly';

  // Scheduling defaults
  static const int defaultReminderHour = 18;
  static const int defaultReminderMinute = 0;

  // API endpoints
  static const String uzbekVoiceSttUrl = 'https://uzbekvoice.ai/api/v1/stt';
  static const String yandexTtsUrl =
      'https://tts.api.cloud.yandex.net/speech/v1/tts:synthesize';
  static const String claudeApiUrl = 'https://api.anthropic.com/v1/messages';
  static const String openaiApiUrl =
      'https://api.openai.com/v1/chat/completions';
  static const String backendBaseUrl = 'https://kotiba-backend.vercel.app/api';

  // Claude model
  static const String claudeModel = 'claude-haiku-20240307';
  static const String openaiModel = 'gpt-4o-mini';

  // Notification
  static const int notificationChannelId = 1;
  static const String notificationChannelName = 'Reminders';
  static const String notificationChannelDesc =
      'Kotiba AI reminder notifications';
  static const String pendingAckPrefix = 'pending_ack_';
  static const int ackTimeoutSeconds = 120;
  static const int defaultBriefingHour = 7;
  static const int defaultEveningSummaryHour = 20;
  static const int morningDigestAlarmId = 910001;
  static const int eveningDigestAlarmId = 910002;
  static const String morningDigestType = 'morning';
  static const String eveningDigestType = 'evening';

  // Theme values
  static const String themeLight = 'light';
  static const String themeDark = 'dark';

  // AI prompt template
  static const String aiPromptTemplate =
      'Sen Kotiba AI nomli o\'zbekcha shaxsiy kotibasan. '
      'Foydalanuvchi aytgan gapdan eslatma uchun strukturalangan ma\'lumot chiqar. '
      'Faqat quyidagi JSON formatda javob ber:\n'
      '{'
      '"title":"",'
      '"category":"work|health|personal",'
      '"suggestedHour":18,'
      '"suggestedMinute":0,'
      '"suggestedDayOffset":0,'
      '"note":"",'
      '"remindBeforeMinutes":0,'
      '"isRepeating":false,'
      '"repeatType":"none|daily|weekly",'
      '"confidence":0.0'
      '}\n'
      'Qoidalar:\n'
      '- title tabiiy va qisqa bo\'lsin\n'
      '- xunuk meta matn yozma\n'
      '- vaqtni o\'zbekcha tabiiy gapdan tushun\n'
      '- faqat JSON qaytar\n'
      'Matn: "{text}"';
}
