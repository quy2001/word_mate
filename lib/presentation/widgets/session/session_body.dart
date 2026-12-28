import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';

/// Nội dung cuộn được và phần chân đứng yên ngay trên bàn phím. Chỗ quá thấp
/// (màn ngang, đang mở bàn phím) thì phần chân cuộn cùng nội dung.
class SessionBody extends StatelessWidget {
  final List<Widget> children;
  final Widget footer;

  const SessionBody({super.key, required this.children, required this.footer});

  static const _minHeightForFixedFooter = 400.0;

  @override
  Widget build(BuildContext context) {
    final side = context.sidePadding(16.w, ContentWidth.card);
    return LayoutBuilder(builder: (context, box) {
      final isFixed = box.maxHeight >= _minHeightForFixedFooter;
      final foot = Padding(padding: EdgeInsets.fromLTRB(side, 8.h, side, 16.h), child: footer);
      return Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(side, 8.h, side, 12.h),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                  ),
                  if (!isFixed) foot,
                ],
              ),
            ),
          ),
          // Lời giải dài và chữ to thì phần chân tự cuộn, không đẩy tràn màn hình
          if (isFixed)
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.6),
              child: SingleChildScrollView(child: foot),
            ),
        ],
      );
    });
  }
}
