import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/l10n/app_localizations.dart';

class StatsRow extends StatelessWidget {
  final int dayStreak;
  final int wordsLearned;
  final int wordsSaved;

  const StatsRow({
    super.key,
    required this.dayStreak,
    required this.wordsLearned,
    required this.wordsSaved,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(child: _StatCard(icon: Icons.local_fire_department, value: dayStreak, label: l10n.dayStreak)),
        SizedBox(width: 16.w),
        Expanded(child: _StatCard(icon: Icons.school_rounded, value: wordsLearned,
          suffix: '/$wordsSaved', label: l10n.learnedOfSaved)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final int value;
  final String suffix;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    this.suffix = '',
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: context.palette.card(0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.palette.line(0.12),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: context.palette.accent.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: context.palette.accentInk, size: 20.sp),
          ),
          SizedBox(height: 12.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: CountText.whole(
              value,
              suffix: suffix,
              style: TextStyle(
                color: context.palette.ink,
                fontSize: 28.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.palette.ink.withValues(alpha: 0.65),
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
