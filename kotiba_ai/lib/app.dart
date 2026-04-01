import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/reminders/screens/reminders_screen.dart';
import 'features/voice/screens/voice_screen.dart';
import 'features/templates/screens/templates_screen.dart';

class KotibaApp extends ConsumerWidget {
  const KotibaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Kotiba AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('uz'),
        Locale('en'),
      ],
      locale: const Locale('uz'),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/reminders': (context) => const RemindersScreen(),
        '/voice': (context) => const VoiceScreen(),
        '/templates': (context) => const TemplatesScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
