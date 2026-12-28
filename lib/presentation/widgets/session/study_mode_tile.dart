import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

enum StudyMode {
  flashCards(Icons.style_rounded),
  exercises(Icons.quiz_outlined),
  sentences(Icons.edit_note_rounded);

  final IconData icon;

  const StudyMode(this.icon);

  String title(AppLocalizations l10n) => switch (this) {
        flashCards => l10n.studyFlashCards,
        exercises => l10n.practiceExercises,
        sentences => l10n.practiceSentences,
      };

  String hint(AppLocalizations l10n) => switch (this) {
        flashCards => l10n.studyFlashCardsHint,
        exercises => l10n.practiceExercisesHint,
        sentences => l10n.practiceSentencesHint,
      };
}

/// Một cách học: biểu tượng, tên và một dòng mô tả.
class StudyModeTile extends StatelessWidget {
  final StudyMode mode;
  final VoidCallback onTap;

  const StudyModeTile({super.key, required this.mode, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    return Pressable(
      child: Material(
        color: palette.fill(0.08),
        borderRadius: BorderRadius.circular(18.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    color: palette.accentStrong,
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                  child: Icon(mode.icon, color: palette.onAccent, size: 22.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode.title(l10n),
                        style: TextStyle(color: palette.ink, fontSize: 16.sp, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        mode.hint(l10n),
                        style: TextStyle(color: palette.ink.withValues(alpha: 0.7), fontSize: 13.sp),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: palette.ink.withValues(alpha: 0.6), size: 22.sp),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hỏi muốn học kiểu nào. Trả về null khi đóng bảng.
Future<StudyMode?> showStudyModes(BuildContext context) => showModalBottomSheet<StudyMode>(
      context: context,
      backgroundColor: context.palette.sheet,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(maxWidth: 520.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppLocalizations.of(context)!.studyModeTitle,
                style: TextStyle(color: context.palette.ink, fontSize: 19.sp, fontWeight: FontWeight.w700),
              ),
              for (final mode in StudyMode.values)
                Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: StudyModeTile(mode: mode, onTap: () => Navigator.of(context).pop(mode)),
                ),
            ],
          ),
        ),
      ),
    );
