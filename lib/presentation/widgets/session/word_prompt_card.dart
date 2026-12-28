import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/utils.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/domain/entities/study_word.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';

/// Khung nền của phần đề bài.
class PromptCard extends StatelessWidget {
  final Widget child;

  const PromptCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: context.palette.card(0.08),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: context.palette.line(0.12)),
        ),
        child: child,
      );
}

/// Từ kèm loại từ, phiên âm, nút nghe; có thể hiện cả nghĩa.
class WordPromptCard extends StatelessWidget {
  final StudyWord word;
  final bool showMeaning;

  const WordPromptCard({super.key, required this.word, this.showMeaning = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final details = [AppUtils.getLocalizedWordType(word.type, l10n), word.ipa].where((t) => t.isNotEmpty).join('  ');
    return PromptCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  word.word,
                  style: TextStyle(color: palette.ink, fontSize: 26.sp, fontWeight: FontWeight.w700, height: 1.2),
                ),
                if (details.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Text(details, style: TextStyle(color: palette.ink.withValues(alpha: 0.7), fontSize: 14.sp)),
                  ),
                if (showMeaning)
                  Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: Text(word.meaning, style: TextStyle(color: palette.ink, fontSize: 18.sp)),
                  ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          CircleIconButton(
            icon: Icons.volume_up_rounded,
            tooltip: l10n.listen,
            onPressed: () => AudioHelper().playWord(context, word: word.word),
          ),
        ],
      ),
    );
  }
}
