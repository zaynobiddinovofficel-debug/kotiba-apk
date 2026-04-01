import '../../../core/database/app_database.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import 'package:flutter/material.dart';

export '../../../core/database/app_database.dart' show Reminder, RemindersCompanion;

extension ReminderX on Reminder {
  bool get isToday {
    final now = DateTime.now();
    return scheduledAt.year == now.year &&
        scheduledAt.month == now.month &&
        scheduledAt.day == now.day;
  }

  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return scheduledAt.year == tomorrow.year &&
        scheduledAt.month == tomorrow.month &&
        scheduledAt.day == tomorrow.day;
  }

  bool get isUpcoming => !isToday && !isTomorrow && scheduledAt.isAfter(DateTime.now());

  String get categoryLabel {
    switch (category) {
      case AppConstants.categoryWork:
        return 'Ish';
      case AppConstants.categoryHealth:
        return 'Salomatlik';
      case AppConstants.categoryPersonal:
        return 'Shaxsiy';
      default:
        return category;
    }
  }

  Color get categoryBg {
    switch (category) {
      case AppConstants.categoryWork:
        return AppColors.catWorkBg;
      case AppConstants.categoryHealth:
        return AppColors.catHealthBg;
      case AppConstants.categoryPersonal:
        return AppColors.catPersonalBg;
      default:
        return AppColors.warmPrimaryLight;
    }
  }

  Color get categoryDot {
    switch (category) {
      case AppConstants.categoryWork:
        return AppColors.catWorkDot;
      case AppConstants.categoryHealth:
        return AppColors.catHealthDot;
      case AppConstants.categoryPersonal:
        return AppColors.catPersonalDot;
      default:
        return AppColors.warmPrimary;
    }
  }

  Color get categoryText {
    switch (category) {
      case AppConstants.categoryWork:
        return AppColors.catWorkText;
      case AppConstants.categoryHealth:
        return AppColors.catHealthText;
      case AppConstants.categoryPersonal:
        return AppColors.catPersonalText;
      default:
        return AppColors.warmPrimaryDark;
    }
  }
}
