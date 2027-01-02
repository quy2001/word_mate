import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/domain/entities/word_pack.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

extension WordPackIcon on WordPackId {
  IconData get icon => switch (this) {
        WordPackId.communication => Icons.forum_outlined,
        WordPackId.work => Icons.work_outline_rounded,
        WordPackId.travel => Icons.luggage_outlined,
        WordPackId.academic => Icons.school_outlined,
      };
}

/// Một dòng dẫn tới bộ từ, hoặc tới danh sách các bộ.
class WordPackTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String note;
  final bool isDone;
  final VoidCallback onTap;

  const WordPackTile({
    super.key,
    required this.icon,
    required this.title,
    required this.note,
    this.isDone = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      child: Material(
        color: palette.card(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
          side: BorderSide(color: palette.line(0.12)),
        ),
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
                  decoration: BoxDecoration(color: palette.accentStrong, borderRadius: BorderRadius.circular(13.r)),
                  child: Icon(icon, color: palette.onAccent, size: 22.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(color: palette.ink, fontSize: 16.sp, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 2.h),
                      Text(note, style: TextStyle(color: palette.ink.withValues(alpha: 0.7), fontSize: 13.sp)),
                    ],
                  ),
                ),
                Icon(
                  isDone ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                  color: isDone ? palette.positive : palette.ink.withValues(alpha: 0.6),
                  size: 22.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Một từ trong bộ: nghĩa, câu mẫu, ô chọn.
class PackWordTile extends StatelessWidget {
  final PackWord word;
  final bool isSaved;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback onListen;

  const PackWordTile({
    super.key,
    required this.word,
    required this.isSaved,
    required this.isSelected,
    required this.onToggle,
    required this.onListen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final soft = palette.ink.withValues(alpha: 0.7);
    return Material(
      color: palette.card(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(color: isSelected ? palette.accentInk.withValues(alpha: 0.6) : palette.line(0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              checked: isSaved ? null : isSelected,
              child: InkWell(
                onTap: isSaved ? null : onToggle,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 12.h, 4.w, 12.h),
                  child: Row(
                    children: [
                      Icon(
                        isSaved || isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                        color: isSaved ? palette.positive : (isSelected ? palette.accentInk : soft),
                        size: 24.sp,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(
                                text: word.word,
                                style: TextStyle(color: palette.ink, fontSize: 17.sp, fontWeight: FontWeight.bold),
                                children: [
                                  TextSpan(
                                    text: '  ${isSaved ? l10n.alreadySaved : AppUtils.getLocalizedWordType(word.type, l10n)}',
                                    style: TextStyle(
                                      color: isSaved ? palette.positive : soft,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(word.meaning, style: TextStyle(color: palette.ink, fontSize: 15.sp, height: 1.4)),
                            SizedBox(height: 4.h),
                            Text(word.sentence, style: TextStyle(color: soft, fontSize: 14.sp, height: 1.35)),
                            Text(word.translation, style: TextStyle(color: soft, fontSize: 13.sp, height: 1.35)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: '${l10n.listen} ${word.word}',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(Icons.volume_up_rounded, color: soft, size: 22.sp),
            onPressed: onListen,
          ),
        ],
      ),
    );
  }
}
