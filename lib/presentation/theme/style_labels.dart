import 'package:flutter/material.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/home_layout.dart';

extension AppStyleLabels on AppStyle {
  String label(AppLocalizations l10n) => switch (this) {
        AppStyle.classic => l10n.styleClassic,
        AppStyle.garden => l10n.styleGarden,
        AppStyle.pond => l10n.stylePond,
        AppStyle.paper => l10n.stylePaper,
        AppStyle.night => l10n.styleNight,
      };

  String dayPart(AppLocalizations l10n) => switch (this) {
        AppStyle.pond => l10n.partNoon,
        AppStyle.paper => l10n.partAfternoon,
        AppStyle.night => l10n.partEvening,
        _ => l10n.partMorning,
      };

  IconData get icon => switch (this) {
        AppStyle.pond => Icons.wb_sunny_outlined,
        AppStyle.paper => Icons.menu_book_rounded,
        AppStyle.night => Icons.nightlight_outlined,
        _ => Icons.local_florist_outlined,
      };
}

extension HomeWidgetLabels on HomeWidgetType {
  String label(AppLocalizations l10n) => switch (this) {
        HomeWidgetType.greeting => l10n.widgetGreeting,
        HomeWidgetType.review => l10n.widgetReview,
        HomeWidgetType.goal => l10n.widgetGoal,
        HomeWidgetType.stats => l10n.widgetStats,
        HomeWidgetType.words => l10n.widgetWords,
        HomeWidgetType.tasks => l10n.widgetTasks,
        HomeWidgetType.progress => l10n.widgetProgress,
        HomeWidgetType.tree => l10n.widgetTree,
        HomeWidgetType.practice => l10n.widgetPractice,
      };

  IconData get icon => switch (this) {
        HomeWidgetType.greeting => Icons.waving_hand_outlined,
        HomeWidgetType.review => Icons.replay_rounded,
        HomeWidgetType.goal => Icons.flag_outlined,
        HomeWidgetType.stats => Icons.local_fire_department_outlined,
        HomeWidgetType.words => Icons.style_outlined,
        HomeWidgetType.tasks => Icons.checklist_rounded,
        HomeWidgetType.progress => Icons.nightlight_outlined,
        HomeWidgetType.tree => Icons.park_outlined,
        HomeWidgetType.practice => Icons.quiz_outlined,
      };
}
