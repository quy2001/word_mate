import 'package:flutter/material.dart';

/// Chạm vào chỗ trống ở bất kỳ đâu thì đóng bàn phím. Nút và ô nhập vẫn nhận
/// chạm của mình trước, nên bấm "Kiểm tra" hay "Lưu" không làm bàn phím nhấp nháy.
class KeyboardDismisser extends StatelessWidget {
  final Widget child;

  const KeyboardDismisser({super.key, required this.child});

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: _close,
        child: child,
      );

  static void _close() {
    final focus = FocusManager.instance.primaryFocus;
    // Chỉ bỏ chọn ô nhập, không đụng tới vị trí của bàn phím rời trên nút
    if (focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) focus!.unfocus();
  }
}

/// Kéo bất kỳ danh sách nào cũng đóng bàn phím.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(BuildContext context) =>
      ScrollViewKeyboardDismissBehavior.onDrag;
}

/// Sang màn khác thì bỏ chọn ô nhập, để lúc quay lại bàn phím không tự bật lên.
class KeyboardRouteObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute && previousRoute != null) KeyboardDismisser._close();
  }
}
