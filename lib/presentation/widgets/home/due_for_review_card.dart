import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/widgets/home/home_primary_button.dart';

class DueForReviewCard extends StatelessWidget {
  final List<Map<String, dynamic>> words;
  final int totalCount;
  final int laterNewWords;
  final VoidCallback? onStartReview;
  final VoidCallback? onLearnMore;

  const DueForReviewCard({
    super.key,
    required this.words,
    required this.totalCount,
    this.laterNewWords = 0,
    this.onStartReview,
    this.onLearnMore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.palette.card(0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.palette.line(0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(
                l10n.dueForReview,
                style: TextStyle(
                  color: context.palette.ink,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                ),
              )),
              if (totalCount > 0) Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: context.palette.badge.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  l10n.wordsPending(totalCount),
                  style: TextStyle(
                    color: context.palette.badgeText,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          if (words.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Center(
                child: Text(
                  l10n.noWordsDue,
                  style: TextStyle(
                    color: context.palette.ink.withValues(alpha: 0.6),
                    fontSize: 14.sp,
                  ),
                ),
              ),
            )
          else
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: words.take(4).map((word) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: context.palette.fill(0.06),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: context.palette.line(0.1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        (word['word'] as String?) ?? '',
                        style: TextStyle(
                          color: context.palette.ink,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if ((word['ipa'] as String? ?? '').isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        (word['ipa'] as String?) ?? '',
                        style: TextStyle(
                          color: context.palette.ink.withValues(alpha: 0.65),
                          fontSize: 12.sp,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          if (words.isNotEmpty) ...[
            SizedBox(height: 16.h),
            HomePrimaryButton(
              label: l10n.startReview,
              icon: Icons.play_arrow_rounded,
              onPressed: onStartReview,
            ),
          ],
          if (laterNewWords > 0) ...[
            SizedBox(height: 12.h),
            Text(
              l10n.newWordsLater(laterNewWords),
              style: TextStyle(color: context.palette.ink.withValues(alpha: 0.7), fontSize: 13.sp),
            ),
            // Còn từ cần ôn thì ưu tiên ôn trước, chưa mời học thêm
            if (words.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 12.h),
                child: HomePrimaryButton(
                  label: l10n.learnMoreNew,
                  icon: Icons.add_circle_outline_rounded,
                  onPressed: onLearnMore,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
