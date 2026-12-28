import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

enum ChoiceMark { none, right, wrong, faded }

/// Một lựa chọn trả lời. Đúng, sai phân biệt bằng cả biểu tượng lẫn màu.
class ChoiceTile extends StatelessWidget {
  final String text;
  final ChoiceMark mark;
  final VoidCallback? onTap;

  const ChoiceTile({super.key, required this.text, required this.mark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = switch (mark) {
      ChoiceMark.right => palette.positive,
      ChoiceMark.wrong => palette.warning,
      _ => null,
    };
    final radius = BorderRadius.circular(16.r);
    return Pressable(
      child: AnimatedOpacity(
        opacity: mark == ChoiceMark.faded ? 0.5 : 1,
        duration: const Duration(milliseconds: 200),
        child: Material(
          color: color?.withValues(alpha: 0.16) ?? palette.card(0.06),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: color ?? palette.line(0.16), width: color == null ? 1 : 1.8),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 54.h),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: palette.ink, fontSize: 16.sp, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (color != null)
                      Icon(
                        mark == ChoiceMark.right ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        color: color,
                        size: 22.sp,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
