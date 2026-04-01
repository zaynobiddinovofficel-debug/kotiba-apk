import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen_l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('uz')
  ];

  /// Application title
  ///
  /// In uz, this message translates to:
  /// **'Kotiba AI'**
  String get appTitle;

  /// Reminders screen title
  ///
  /// In uz, this message translates to:
  /// **'Eslatmalar'**
  String get reminders;

  /// Today section header
  ///
  /// In uz, this message translates to:
  /// **'BUGUN'**
  String get today;

  /// Tomorrow section header
  ///
  /// In uz, this message translates to:
  /// **'ERTAGA'**
  String get tomorrow;

  /// Upcoming section header
  ///
  /// In uz, this message translates to:
  /// **'KEYINGI'**
  String get upcoming;

  /// Empty state title
  ///
  /// In uz, this message translates to:
  /// **'Eslatmalar yo\'q'**
  String get noReminders;

  /// Empty state hint
  ///
  /// In uz, this message translates to:
  /// **'Mikrofon tugmasini bosib yangi eslatma qo\'shing'**
  String get noRemindersHint;

  /// Voice screen title
  ///
  /// In uz, this message translates to:
  /// **'Ovozli eslatma'**
  String get voiceReminder;

  /// Voice idle hint
  ///
  /// In uz, this message translates to:
  /// **'Tugmani bosib gapiring'**
  String get speakNow;

  /// Recording status
  ///
  /// In uz, this message translates to:
  /// **'Gapiring...'**
  String get recording;

  /// Processing status
  ///
  /// In uz, this message translates to:
  /// **'Qayta ishlanmoqda...'**
  String get processing;

  /// Done status
  ///
  /// In uz, this message translates to:
  /// **'Tayyor!'**
  String get ready;

  /// Save button
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get save;

  /// Cancel button
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancel;

  /// Settings title
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get settings;

  /// AI provider section
  ///
  /// In uz, this message translates to:
  /// **'AI Provayder'**
  String get aiProvider;

  /// API keys section
  ///
  /// In uz, this message translates to:
  /// **'API Kalitlar'**
  String get apiKeys;

  /// Appearance section
  ///
  /// In uz, this message translates to:
  /// **'Ko\'rinish'**
  String get appearance;

  /// Dark mode toggle
  ///
  /// In uz, this message translates to:
  /// **'Qorong\'u rejim'**
  String get darkMode;

  /// Success snackbar
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi!'**
  String get savedSuccess;

  /// Templates title
  ///
  /// In uz, this message translates to:
  /// **'Shablonlar'**
  String get templates;

  /// Work category
  ///
  /// In uz, this message translates to:
  /// **'Ish'**
  String get work;

  /// Health category
  ///
  /// In uz, this message translates to:
  /// **'Salomatlik'**
  String get health;

  /// Personal category
  ///
  /// In uz, this message translates to:
  /// **'Shaxsiy'**
  String get personal;

  /// Medicine template
  ///
  /// In uz, this message translates to:
  /// **'Dori ichish'**
  String get medicine;

  /// Meeting template
  ///
  /// In uz, this message translates to:
  /// **'Yig\'ilish'**
  String get meeting;

  /// Sport template
  ///
  /// In uz, this message translates to:
  /// **'Sport'**
  String get sport;

  /// Water template
  ///
  /// In uz, this message translates to:
  /// **'Suv ichish'**
  String get water;

  /// Reading template
  ///
  /// In uz, this message translates to:
  /// **'O\'qish'**
  String get reading;

  /// No internet error
  ///
  /// In uz, this message translates to:
  /// **'Internet ulanishi yo\'q'**
  String get noInternetError;

  /// Microphone permission error
  ///
  /// In uz, this message translates to:
  /// **'Mikrofon ruxsati berilmagan'**
  String get microphonePermissionError;

  /// Settings saved message
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar saqlandi'**
  String get settingsSaved;

  /// Reminder saved message
  ///
  /// In uz, this message translates to:
  /// **'Eslatma saqlandi!'**
  String get reminderSaved;

  /// AI suggestion label
  ///
  /// In uz, this message translates to:
  /// **'AI taklif'**
  String get aiSuggestion;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'uz': return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
