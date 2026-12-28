import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

/// Chạm chữ bên dưới để đưa lên câu, chạm chữ trên câu để trả về.
class ArrangeBoard extends StatelessWidget {
  final List<String> words;
  final List<int> picked;

  /// Null khi đã chấm.
  final ValueChanged<List<int>>? onChanged;

  const ArrangeBoard({super.key, required this.words, required this.picked, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: BoxConstraints(minHeight: 116.h),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: palette.fill(0.06),
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: palette.line(0.2)),
          ),
          child: Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final i in picked)
                _Chip(
                  text: words[i],
                  isPicked: true,
                  onTap: onChanged == null ? null : () => onChanged!([...picked]..remove(i)),
                ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final (i, word) in words.indexed)
              // Giữ chỗ của chữ đã chọn để các chữ còn lại không nhảy vị trí
              Visibility(
                visible: !picked.contains(i),
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: _Chip(
                  text: word,
                  isPicked: false,
                  onTap: onChanged == null || picked.contains(i) ? null : () => onChanged!([...picked, i]),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final bool isPicked;
  final VoidCallback? onTap;

  const _Chip({required this.text, required this.isPicked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: isPicked ? palette.accentStrong : palette.card(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(color: isPicked ? palette.accentStrong : palette.line(0.2)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                text,
                style: TextStyle(
                  color: isPicked ? palette.onAccent : palette.ink,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
