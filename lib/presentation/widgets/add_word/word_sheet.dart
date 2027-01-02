import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/add_word/sheet_error_text.dart';

/// Khung của bảng thêm và sửa từ: tiêu đề và hàng nút đứng yên, chỉ phần giữa
/// cuộn, nên nút lưu luôn nằm ngay trên bàn phím.
class WordSheet extends StatelessWidget {
  final String title;

  /// Dòng báo dưới tiêu đề, ví dụ từ vừa lưu.
  final String? notice;
  final String? error;
  final List<Widget> children;
  final List<Widget> buttons;

  const WordSheet({
    super.key,
    required this.title,
    this.notice,
    this.error,
    required this.children,
    required this.buttons,
  });

  /// Còn ít chỗ hơn mức này (chia màn hình, máy rất nhỏ) thì nút cuộn cùng nội dung.
  static const _minHeightForFixedButtons = 280.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.sheet,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          border: Border(top: BorderSide(color: palette.line(0.18), width: 1.2)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 30, offset: const Offset(0, -6)),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: LayoutBuilder(builder: (context, constraints) {
            final isFixed = constraints.maxHeight >= _minHeightForFixedButtons;
            final footer = _footer(context, isFixed: isFixed);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _header(context),
                Flexible(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [...children, if (!isFixed) footer],
                    ),
                  ),
                ),
                if (isFixed) footer,
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 8.h),
      child: Column(
        children: [
          Container(
            width: 40.w,
            height: 4,
            decoration: BoxDecoration(color: palette.fill(0.3), borderRadius: BorderRadius.circular(2)),
          ),
          SizedBox(height: 10.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.ink, fontSize: 20.sp, fontWeight: FontWeight.w700),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: notice == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Semantics(
                      liveRegion: true,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_rounded, color: palette.positive, size: 16.sp),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              notice!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: palette.positive, fontSize: 13.sp, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, {required bool isFixed}) {
    final row = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (error != null) SheetErrorText(error!),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, button) in buttons.indexed) ...[
                if (i > 0) SizedBox(width: 10.w),
                Expanded(child: button),
              ],
            ],
          ),
        ),
      ],
    );
    if (!isFixed) return Padding(padding: EdgeInsets.only(top: 20.h), child: row);
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: context.palette.line(0.1)))),
      child: row,
    );
  }
}

/// Nút trong hàng nút của [WordSheet]. [isReady] là false thì nút mờ đi nhưng vẫn
/// bấm được, để màn hình chỉ ra ô còn thiếu.
class SheetButton extends StatelessWidget {
  final String label;
  final bool isPrimary;
  final bool isReady;
  final bool isBusy;
  final VoidCallback onPressed;

  const SheetButton({
    super.key,
    required this.label,
    this.isPrimary = true,
    required this.isReady,
    this.isBusy = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isFilled = isPrimary && isReady;
    final color = isFilled
        ? palette.onAccent
        : isReady
            ? palette.accentLink
            : palette.ink.withValues(alpha: 0.6);
    final radius = BorderRadius.circular(26.r);
    return Pressable(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        constraints: const BoxConstraints(minHeight: 50),
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: isPrimary
              ? LinearGradient(
                  colors: isFilled
                      ? [palette.accentStrong, palette.accentDeep]
                      : [palette.fill(0.1), palette.fill(0.1)],
                )
              : null,
          border: isPrimary
              ? null
              : Border.all(color: isReady ? palette.accentLink.withValues(alpha: 0.6) : palette.line(0.18)),
          boxShadow: [
            if (isFilled)
              BoxShadow(color: palette.accent.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 4)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: isBusy ? null : onPressed,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8),
              child: Center(
                child: isBusy && isPrimary
                    ? SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
                      )
                    : Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: color,
                          fontSize: isPrimary ? 16.sp : 14.sp,
                          fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
