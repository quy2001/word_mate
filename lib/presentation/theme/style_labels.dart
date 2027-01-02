import 'package:flutter/material.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/home_layout.dart';

extension AppStyleLabels on AppStyle {
  String label(AppLocalizations l10n) => switch (this) {
        AppStyle.classic => l10n.styleClassic,
        AppStyle.terrace => l10n.styleTerrace,
        AppStyle.bay => l10n.styleBay,
        AppStyle.oldTown => l10n.styleOldTown,
        AppStyle.riverNight => l10n.styleRiverNight,
      };

  IconData get icon => switch (this) {
        AppStyle.bay => Icons.sailing_outlined,
        AppStyle.oldTown => Icons.holiday_village_outlined,
        AppStyle.riverNight => Icons.nightlight_outlined,
        _ => Icons.grass_rounded,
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
        HomeWidgetType.progress => Icons.bar_chart_rounded,
        HomeWidgetType.tree => Icons.park_outlined,
        HomeWidgetType.practice => Icons.quiz_outlined,
      };
}
