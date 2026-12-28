import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:word_mate/presentation/motion/entrance.dart';

/// Đổi giao diện theo vòng tròn loang ra từ chỗ người dùng chạm: chụp lại màn
/// hình cũ, đổi giao diện bên dưới, rồi khoét dần tấm ảnh cũ.
class StyleReveal extends StatefulWidget {
  final Widget child;

  const StyleReveal({super.key, required this.child});

  /// Thực hiện [change] kèm hiệu ứng, tâm loang nằm giữa widget [from].
  static void run(BuildContext from, VoidCallback change) {
    final state = from.findAncestorStateOfType<_StyleRevealState>();
    if (state == null || from.reduceMotion) return change();
    state._run(from, change);
  }

  @override
  State<StyleReveal> createState() => _StyleRevealState();
}

class _StyleRevealState extends State<StyleReveal> with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  late final AnimationController _controller;
  late final AppLifecycleListener _lifecycle;
  ui.Image? _before;
  Offset _center = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 650))
      ..addStatusListener((status) {
        if (status.isCompleted) _clear();
      });
    // Rời app giữa chừng thì bỏ ảnh chụp, không giữ bộ nhớ đồ hoạ khi chạy nền
    _lifecycle = AppLifecycleListener(onInactive: _clear);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    _before?.dispose();
    super.dispose();
  }

  void _clear() {
    if (_before == null) return;
    _controller.stop();
    final image = _before;
    setState(() => _before = null);
    image?.dispose();
  }

  void _run(BuildContext from, VoidCallback change) {
    final boundary = _boundary.currentContext?.findRenderObject();
    final origin = from.findRenderObject();
    if (boundary is! RenderRepaintBoundary || origin is! RenderBox) return change();
    final ui.Image image;
    try {
      image = boundary.toImageSync(pixelRatio: min(2, MediaQuery.devicePixelRatioOf(context)));
    } catch (e) {
      debugPrint('Style reveal error: $e');
      return change();
    }
    _before?.dispose();
    setState(() {
      _before = image;
      _center = origin.localToGlobal(origin.size.center(Offset.zero), ancestor: boundary);
    });
    change();
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => Stack(
        textDirection: TextDirection.ltr,
        fit: StackFit.expand,
        children: [
          RepaintBoundary(key: _boundary, child: widget.child),
          if (_before case final image?)
            IgnorePointer(child: CustomPaint(painter: _HolePainter(image, _center, _controller))),
        ],
      );
}

class _HolePainter extends CustomPainter {
  final ui.Image image;
  final Offset center;
  final Animation<double> time;

  _HolePainter(this.image, this.center, this.time) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final far = [Offset.zero, Offset(size.width, 0), Offset(0, size.height), Offset(size.width, size.height)]
        .map((corner) => (corner - center).distance)
        .reduce(max);
    final t = Curves.easeInOutCubic.transform(time.value);
    final radius = far * t;
    final page = Offset.zero & size;
    canvas
      ..save()
      ..clipPath(Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(page)
        ..addOval(Rect.fromCircle(center: center, radius: radius)))
      ..drawImageRect(image, Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()), page, Paint())
      ..restore()
      // Viền sáng chạy theo mép loang
      ..drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14 * (1 - t) + 1
          ..color = Colors.white.withValues(alpha: 0.35 * (1 - t)),
      );
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.image != image || old.center != center;
}
