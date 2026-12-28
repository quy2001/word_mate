import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class GreetingCard extends StatelessWidget {
  final String nickname;
  final String? avatarPath;

  const GreetingCard({
    super.key,
    required this.nickname,
    this.avatarPath,
  });

  String _getGreeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.goodMorning;
    if (hour < 17) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).languageCode;
    final dateStr = DateFormat('EEEE, dd MMM', locale).format(now);

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.palette.card(0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.palette.line(0.12),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_getGreeting(l10n)} ✨',
                style: TextStyle(
                  color: context.palette.ink,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                dateStr,
                style: TextStyle(
                  color: context.palette.ink.withValues(alpha: 0.6),
                  fontSize: 13.sp,
                ),
              ),
            ],
          )),
          SizedBox(width: 12.w),
          Column(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.palette.accent.withValues(alpha: 0.6),
                    width: 2.w,
                  ),
                ),
                child: ClipOval(
                  child: avatarPath != null
                      ? Image.asset(avatarPath!, fit: BoxFit.cover)
                      : Icon(Icons.person, color: context.palette.ink, size: 28.sp),
                ),
              ),
              SizedBox(height: 4.h),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 110.w),
                child: Text(
                  nickname.isEmpty ? l10n.defaultNickname : nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.palette.accentSoft,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
