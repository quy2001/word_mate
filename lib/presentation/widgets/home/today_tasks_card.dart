import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/home/home_card.dart';

/// Ba việc nhỏ mỗi ngày, tự đánh dấu xong theo dữ liệu học.
class TodayTasksCard extends StatelessWidget {
  /// Chưa lưu từ nào thì việc đầu tiên là thêm từ, chưa có gì để ôn.
  final bool hasWords;
  final int dueLearned;
  final int learnedToday;
  final int dailyGoal;
  final int newWordsToday;
  final int addedToday;
  final VoidCallback onReview;
  final VoidCallback onAddWord;

  const TodayTasksCard({
    super.key,
    required this.hasWords,
    required this.dueLearned,
    required this.learnedToday,
    required this.dailyGoal,
    required this.newWordsToday,
    required this.addedToday,
    required this.onReview,
    required this.onAddWord,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final review = (
      title: !hasWords
          ? l10n.taskReviewLater
          : dueLearned > 0
              ? l10n.taskReview(dueLearned)
              : l10n.taskReviewDone,
      done: hasWords && dueLearned == 0,
      onTap: hasWords ? onReview : null,
    );
    final add = (title: l10n.taskAdd, done: addedToday > 0, onTap: onAddWord);
    final tasks = [
      hasWords ? review : add,
      (
        title: l10n.taskLearn(dailyGoal),
        done: learnedToday >= dailyGoal,
        // Hết từ mới để học thì phải thêm từ trước
        onTap: newWordsToday > 0 ? onReview : onAddWord,
      ),
      hasWords ? add : review,
    ];
    final done = tasks.where((t) => t.done).length;
    final next = tasks.indexWhere((t) => !t.done);

    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.widgetTasks, style: HomeCard.titleStyle(context))),
              Icon(
                next < 0 ? Icons.emoji_events_outlined : Icons.wb_twilight_rounded,
                color: context.palette.navMark,
                size: 28.sp,
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            next < 0 ? l10n.tasksAllDone : l10n.tasksSummary(done, tasks.length - done),
            style: HomeCard.noteStyle(context),
          ),
          for (final (i, task) in tasks.indexed) ...[
            SizedBox(height: i == 0 ? 14.h : 10.h),
            _TaskRow(
              number: i + 1,
              title: task.title,
              done: task.done,
              isNext: i == next,
              onTap: task.done ? null : task.onTap,
            ),
          ],
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  final int number;
  final String title;
  final bool done;
  final bool isNext;
  final VoidCallback? onTap;

  const _TaskRow({
    required this.number,
    required this.title,
    required this.done,
    required this.isNext,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = isNext ? palette.onAccent : palette.ink;
    return Semantics(
      checked: done,
      child: Material(
        color: isNext ? palette.accentStrong : palette.fill(0.08),
        borderRadius: BorderRadius.circular(18.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 56.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 30.w,
                    child: done
                        ? CircleAvatar(
                            radius: 13.w,
                            backgroundColor: palette.accentStrong,
                            child: Icon(Icons.check_rounded, color: palette.onAccent, size: 17.sp),
                          )
                        : Text(
                            '$number',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: color,
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: done ? color.withValues(alpha: 0.7) : color,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: color.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  if (onTap != null) Icon(Icons.chevron_right_rounded, color: color.withValues(alpha: 0.7), size: 22.sp),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
