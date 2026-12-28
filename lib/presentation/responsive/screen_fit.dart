import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/constants.dart';

/// Chọn tỉ lệ cho `.w`, `.h`, `.sp` theo cỡ cửa sổ. Điện thoại co giãn theo bản
/// thiết kế; tablet chỉ to hơn một chút, phần rộng thêm dành cho bố cục nhiều cột.
class ScreenFit extends StatefulWidget {
  final Widget child;

  const ScreenFit({super.key, required this.child});

  /// Cửa sổ hẹp hơn mức này thì coi như điện thoại.
  static const tabletWidth = 600.0;

  /// Tỉ lệ ngang và dọc cho cửa sổ [size].
  static (double, double) scaleOf(Size size) {
    if (size.isEmpty) return (1, 1);
    if (size.width >= tabletWidth || size.width > size.height) {
      final short = size.shortestSide;
      final scale = 1 + 0.25 * ((short - 600) / 400).clamp(0.0, 1.0);
      return (scale, scale);
    }
    final w = min(1.25, size.width / Constants.kDesignWidth);
    // Cửa sổ chia đôi trên tablet rất cao hoặc rất lùn, không để khoảng cách
    // dọc giãn ra hay bẹp lại theo
    final h = (size.height / Constants.kDesignHeight).clamp(w * 0.8, w * 1.25);
    return (w, h);
  }

  static Size designSize(Size size) {
    final (w, h) = scaleOf(size);
    return size.isEmpty
        ? const Size(Constants.kDesignWidth, Constants.kDesignHeight)
        : Size(size.width / w, size.height / h);
  }

  @override
  State<ScreenFit> createState() => _ScreenFitState();
}

class _ScreenFitState extends State<ScreenFit> with WidgetsBindingObserver {
  Size? _size;
  bool? _isTablet;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _size ??= View.of(context).physicalSize;
    _lockOrientation();
  }

  @override
  void didChangeMetrics() {
    final size = View.of(context).physicalSize;
    if (size == _size) return; // bàn phím hiện ra cũng gọi vào đây
    _size = size;
    _lockOrientation();
    // Các widget const cũng phải tính lại kích thước khi xoay máy hoặc chia màn hình
    _rebuildTree(context as Element);
  }

  void _rebuildTree(Element element) {
    element
      ..markNeedsBuild()
      ..visitChildren(_rebuildTree);
  }

  /// Tablet xoay được mọi hướng, điện thoại chỉ dùng dọc. Xét theo màn hình của
  /// máy, không theo cửa sổ, để chia đôi màn hình không làm máy bị khoá xoay.
  void _lockOrientation() {
    final display = View.of(context).display;
    final short = display.size.shortestSide / display.devicePixelRatio;
    if (!short.isFinite || short <= 0) return;
    final isTablet = short >= ScreenFit.tabletWidth;
    if (isTablet == _isTablet) return;
    _isTablet = isTablet;
    SystemChrome.setPreferredOrientations(
      isTablet ? DeviceOrientation.values : const [DeviceOrientation.portraitUp],
    );
  }

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
        designSize: ScreenFit.designSize(MediaQuery.sizeOf(context)),
        child: widget.child,
      );
}

/// Bề ngang tối đa của nội dung, tính theo đơn vị thiết kế.
abstract final class ContentWidth {
  static const form = 440.0, card = 520.0, page = 640.0, wide = 800.0, grid = 1040.0;
}

extension ScreenFitContext on BuildContext {
  bool get isTabletWidth => MediaQuery.sizeOf(this).width >= ScreenFit.tabletWidth;

  bool get isLandscape {
    final size = MediaQuery.sizeOf(this);
    return size.width > size.height;
  }

  /// Lề trái phải để nội dung nằm giữa và không rộng quá [maxWidth]. Màn hẹp thì
  /// giữ lề [base]. Dùng lề thay cho khung giới hạn để cả trang vẫn cuộn được.
  double sidePadding(double base, double maxWidth) =>
      max(base, (MediaQuery.sizeOf(this).width - maxWidth.w) / 2);

  /// Số cột vừa với phần nội dung nằm trong [sidePadding], mỗi cột rộng ít nhất
  /// [minWidth] và cách nhau [gap] (đơn vị thiết kế).
  int columns(double maxWidth, {required double minWidth, double gap = 16, int atLeast = 1}) {
    final room = MediaQuery.sizeOf(this).width - 2 * sidePadding(20.w, maxWidth);
    return max(atLeast, (room / 1.w + gap) ~/ (minWidth + gap));
  }
}
