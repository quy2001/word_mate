import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

/// Nút tròn chỉ có icon, vùng chạm tối thiểu 44px và có nhãn cho trình đọc màn hình.
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: 20.sp,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      style: IconButton.styleFrom(
        foregroundColor: context.palette.ink,
        disabledForegroundColor: context.palette.ink.withValues(alpha: 0.3),
        backgroundColor: context.palette.fill(0.08),
        disabledBackgroundColor: context.palette.fill(0.04),
        side: BorderSide(color: context.palette.line(0.12)),
        shape: const CircleBorder(),
      ),
      icon: Icon(icon),
    );
  }
}
