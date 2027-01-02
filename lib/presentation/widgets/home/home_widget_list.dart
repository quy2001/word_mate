import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';
import 'package:word_mate/presentation/theme/home_layout.dart';
import 'package:word_mate/presentation/views/appearance/appearance_screen.dart';
import 'package:word_mate/presentation/views/home/bloc/home_state.dart';
import 'package:word_mate/presentation/widgets/home/due_for_review_card.dart';
import 'package:word_mate/presentation/widgets/home/greeting_card.dart';
import 'package:word_mate/presentation/widgets/home/home_card.dart';
import 'package:word_mate/presentation/widgets/home/home_primary_button.dart';
import 'package:word_mate/presentation/widgets/home/practice_card.dart';
import 'package:word_mate/presentation/widgets/home/stats_row.dart';
import 'package:word_mate/presentation/widgets/home/today_goal_card.dart';
import 'package:word_mate/presentation/widgets/home/today_tasks_card.dart';
import 'package:word_mate/presentation/widgets/home/today_words_section.dart';
import 'package:word_mate/presentation/widgets/home/week_progress_card.dart';
import 'package:word_mate/presentation/widgets/home/welcome_card.dart';
import 'package:word_mate/presentation/widgets/home/word_tree_card.dart';

/// Các việc widget trang chủ có thể yêu cầu.
class HomeActions {
  final VoidCallback addWord;
  final VoidCallback choosePack;
  final VoidCallback review;
  final VoidCallback learnMore;
  final VoidCallback practice;
  final VoidCallback useWords;
  final ValueChanged<int> openWord;

  const HomeActions({
    required this.addWord,
    required this.choosePack,
    required this.review,
    required this.learnMore,
    required this.practice,
    required this.useWords,
    required this.openWord,
  });
}

/// Các widget trang chủ theo đúng thứ tự người dùng đã xếp, tự chừa lề hai bên.
/// Màn rộng thì chia hai cột, widget kế tiếp vào cột đang ngắn hơn.
class HomeWidgetList extends StatelessWidget {
  final HomeState state;
  final HomeActions actions;

  /// Đứng đầu cột trái khi chia hai cột.
  final Widget? lead;

  const HomeWidgetList({super.key, required this.state, required this.actions, this.lead});

  static bool hasTwoColumns(BuildContext context) => context.columns(ContentWidth.grid, minWidth: 300) > 1;

  @override
  Widget build(BuildContext context) {
    final layout = context.select((AppearanceCubit c) => c.state.layout);
    final visible = layout.visible.toList();
    final isNewUser = state.totalWordsSaved == 0;

    // Kèm chiều cao ước chừng để hai cột dài gần bằng nhau
    final children = <(Widget, int)>[];
    final welcome = (WelcomeCard(onAddWord: actions.addWord, onChoosePack: actions.choosePack), 240);
    var welcomed = false;
    for (final type in visible) {
      // Chưa có từ thì chưa có gì để luyện
      if (isNewUser && type == HomeWidgetType.practice) continue;
      if (isNewUser && (type == HomeWidgetType.review || type == HomeWidgetType.words)) {
        // Chưa có từ nào thì thay danh sách từ bằng lời mời thêm từ, chỉ một lần
        if (!welcomed) children.add(welcome);
        welcomed = true;
        continue;
      }
      children.add((_build(type), _heightOf(type)));
    }
    if (isNewUser && !welcomed) children.insert(0, welcome);
    if (visible.isEmpty) children.add((const _EmptyLayoutCard(), 130));

    final isSplit = hasTwoColumns(context) && children.length + (lead == null ? 0 : 1) > 2;
    if (!isSplit) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: context.sidePadding(20.w, ContentWidth.card)),
        child: _column([if (lead != null) lead!, for (final (child, _) in children) child]),
      );
    }

    // Lời chào đứng đầu thì trải hết bề ngang như một tiêu đề
    final header = lead == null && children.first.$1 is GreetingCard ? children.removeAt(0).$1 : null;
    final sides = [
      [if (lead != null) lead!],
      <Widget>[],
    ];
    final heights = [lead == null ? 0 : 420, 0];
    for (final (child, height) in children) {
      final side = heights[1] < heights[0] ? 1 : 0;
      sides[side].add(child);
      heights[side] += height + 16;
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.sidePadding(20.w, ContentWidth.grid)),
      child: Column(
        children: [
          if (header != null) ...[
            Entrance(key: const ValueKey(GreetingCard), child: header),
            SizedBox(height: 16.h),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _column(sides[0])),
              SizedBox(width: 16.w),
              Expanded(child: _column(sides[1], from: 1)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _column(List<Widget> children, {int from = 0}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) SizedBox(height: 16.h),
            Entrance(key: ValueKey(child.runtimeType), index: i + from, child: child),
          ],
        ],
      );

  int _heightOf(HomeWidgetType type) => switch (type) {
        HomeWidgetType.greeting => 115,
        HomeWidgetType.review => 270,
        HomeWidgetType.goal => 135,
        HomeWidgetType.stats => 165,
        HomeWidgetType.words => 130 + 150 * min(3, (state.dueForReviewWords.length + 1) ~/ 2),
        HomeWidgetType.tasks => 260,
        HomeWidgetType.progress => 300,
        HomeWidgetType.tree => 340,
        HomeWidgetType.practice => 225,
      };

  Widget _build(HomeWidgetType type) => switch (type) {
        HomeWidgetType.greeting => GreetingCard(nickname: state.nickname, avatarPath: state.avatarPath),
        HomeWidgetType.review => DueForReviewCard(
            words: state.dueForReviewWords,
            totalCount: state.dueForReviewCount,
            laterNewWords: state.laterNewWords,
            onStartReview: actions.review,
            onLearnMore: actions.learnMore,
          ),
        HomeWidgetType.goal => TodayGoalCard(
            todayLearned: state.todayLearnedCount,
            dailyGoal: state.dailyGoal,
            newWordsToday: state.newWordsToday,
          ),
        HomeWidgetType.stats => StatsRow(
            dayStreak: state.dayStreak,
            wordsLearned: state.learnedWords,
            wordsSaved: state.totalWordsSaved,
          ),
        HomeWidgetType.words => TodayWordsSection(
            todoWords: state.dueForReviewWords,
            todoCount: state.dueForReviewCount,
            doneWords: state.activity.doneWords,
            doneCount: state.activity.doneCount,
            laterNewWords: state.laterNewWords,
            onStart: actions.review,
            onLearnMore: actions.learnMore,
            onAddWord: actions.addWord,
            onOpenWord: actions.openWord,
          ),
        HomeWidgetType.tasks => TodayTasksCard(
            hasWords: state.totalWordsSaved > 0,
            dueLearned: state.dueLearnedCount,
            learnedToday: state.todayLearnedCount,
            dailyGoal: state.dailyGoal,
            newWordsToday: state.newWordsToday,
            addedToday: state.activity.addedCount,
            onReview: actions.review,
            onAddWord: actions.addWord,
          ),
        HomeWidgetType.progress => WeekProgressCard(
            learnedToday: state.todayLearnedCount,
            dailyGoal: state.dailyGoal,
            week: state.activity.week,
          ),
        HomeWidgetType.tree => WordTreeCard(
            totalReviews: state.activity.totalReviews,
            reviewsToday: state.activity.reviewsToday,
            dayStreak: state.dayStreak,
          ),
        HomeWidgetType.practice => PracticeCard(onExercises: actions.practice, onSentences: actions.useWords),
      };
}

class _EmptyLayoutCard extends StatelessWidget {
  const _EmptyLayoutCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HomeCard(
      child: Column(
        children: [
          Text(l10n.homeEmpty, textAlign: TextAlign.center, style: HomeCard.noteStyle(context)),
          SizedBox(height: 14.h),
          HomePrimaryButton(
            label: l10n.homeCustomize,
            icon: Icons.widgets_outlined,
            onPressed: () => AppearanceScreen.open(context),
          ),
        ],
      ),
    );
  }
}
