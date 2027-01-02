import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/widgets/home/home_primary_button.dart';

/// Hướng dẫn bước đầu tiên khi người dùng chưa có từ nào.
class WelcomeCard extends StatelessWidget {
  final VoidCallback onAddWord;
  final VoidCallback onChoosePack;

  const WelcomeCard({super.key, required this.onAddWord, required this.onChoosePack});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.palette.card(0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: context.palette.accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.welcomeTitle,
            style: TextStyle(color: context.palette.ink, fontSize: 17.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6.h),
          Text(
            l10n.welcomeMessage,
            style: TextStyle(
              color: context.palette.ink.withValues(alpha: 0.75),
              fontSize: 14.sp,
              height: 1.4,
            ),
          ),
          SizedBox(height: 16.h),
          HomePrimaryButton(
            label: l10n.choosePack,
            icon: Icons.auto_stories_rounded,
            onPressed: onChoosePack,
          ),
          SizedBox(height: 4.h),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: onAddWord,
              style: TextButton.styleFrom(
                foregroundColor: context.palette.accentInk,
                minimumSize: const Size(0, 48),
              ),
              icon: Icon(Icons.add_rounded, size: 20.sp),
              label: Text(l10n.addFirstWord, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
