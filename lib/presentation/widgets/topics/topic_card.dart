import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/l10n/app_localizations.dart';

class TopicCard extends StatelessWidget {
  final String name;
  final int wordCount;
  final Color themeColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isEditMode;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TopicCard({
    super.key,
    required this.name,
    required this.wordCount,
    required this.themeColor,
    this.onTap,
    this.onLongPress,
    this.isEditMode = false,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Stack(
          children: [
            // Background and Border
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: context.palette.tile,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: context.palette.line(0.08),
                    width: 2,
                  ),
                ),
              ),
            ),
            // Fading background gradient matching themeColor
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24.r),
                  gradient: LinearGradient(
                    colors: [
                      themeColor.withValues(alpha: 0.15),
                      themeColor.withValues(alpha: 0.02),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            // Top glowing border highlight
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 3.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      themeColor.withValues(alpha: 0.2),
                      themeColor,
                      themeColor.withValues(alpha: 0.2),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: themeColor.withValues(alpha: 0.6),
                      blurRadius: 8.r,
                      spreadRadius: 1.r,
                    ),
                  ],
                ),
              ),
            ),
            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.palette.ink,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      l10n.wordsCount(wordCount),
                      style: TextStyle(
                        color: context.palette.ink.withValues(alpha: 0.65),
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Nhấn giữ thẻ: xoá ở góc trái, sửa ở góc phải
              if (isEditMode && onDelete != null)
                Positioned(
                  top: 0,
                  left: 0,
                  child: _CornerButton(
                    icon: Icons.close_rounded,
                    color: const Color(0xFFD32F2F),
                    tooltip: l10n.deleteTopic,
                    onPressed: onDelete,
                  ),
                ),
              if (isEditMode && onEdit != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: _CornerButton(
                    icon: Icons.edit_rounded,
                    color: context.palette.accentStrong,
                    tooltip: l10n.editTopic,
                    onPressed: onEdit,
                  ),
                ),
            ],
          ),
        ),
      );
  }
}

/// Nút tròn ở góc thẻ, vùng chạm rộng hơn phần nhìn thấy.
class _CornerButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback? onPressed;

  const _CornerButton({required this.icon, required this.color, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        icon: Container(
          padding: EdgeInsets.all(5.w),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2)),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 16.sp),
        ),
      );
}
