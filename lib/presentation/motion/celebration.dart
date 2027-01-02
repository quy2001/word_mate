import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';

/// Mưa giấy, cánh hoa, lá hoặc sao (tuỳ giao diện) phủ lên màn hình một lần.
class Celebration {
  static void show(BuildContext context) {
    HapticFeedback.mediumImpact();
    if (context.reduceMotion) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final palette = context.palette;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _Rain(
        palette: palette,
        onDone: () => entry
          ..remove()
          ..dispose(),
      ),
    );
    overlay.insert(entry);
  }
}

class _Rain extends StatefulWidget {
  final AppPalette palette;
  final VoidCallback onDone;

  const _Rain({required this.palette, required this.onDone});

  @override
  State<_Rain> createState() => _RainState();
}

class _RainState extends State<_Rain> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
    ..forward().then((_) => widget.onDone());

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(size: Size.infinite, painter: _RainPainter(_controller, widget.palette.style)),
          ),
        ),
      );
}

typedef _Piece = ({Offset from, Offset speed, double size, double spin, double delay, Color color});

class _RainPainter extends CustomPainter {
  final Animation<double> time;
  final AppStyle style;
  final List<_Piece> _pieces;

  _RainPainter(this.time, this.style)
      : _pieces = _scatter(style),
        super(repaint: time);

  static List<Color> _colors(AppStyle style) => switch (style) {
        AppStyle.classic => const [Color(0xFF9D63FF), Color(0xFF2FE3D6), Color(0xFFFFC46B), Color(0xFFFF8FB3), Color(0xFF6FE08D)],
        AppStyle.terrace => const [Color(0xFFF5C542), Color(0xFFE59F2C), Color(0xFFFFE28A), Color(0xFF7FB86F), Color(0xFFB9CF7A)],
        AppStyle.bay => const [Color(0xFF45B7B4), Color(0xFFD9582E), Color(0xFFE9933A), Color(0xFF8FD3EE)],
        AppStyle.oldTown => const [Color(0xFFE23D32), Color(0xFFF29A2E), Color(0xFF9B4FC0), Color(0xFF2F9E8F), Color(0xFFE8558A)],
        AppStyle.riverNight => const [Color(0xFFFFC46B), Color(0xFFFF8FB1), Color(0xFFFFF0C4), Color(0xFFD79BFF)],
      };

  /// Bắn lên từ hai góc dưới. Vị trí và vận tốc tính theo phần của màn hình.
  static List<_Piece> _scatter(AppStyle style) {
    final random = Random();
    final colors = _colors(style);
    return [
      for (var i = 0; i < 90; i++)
        () {
          final isLeft = i.isEven;
          final push = 0.35 + random.nextDouble() * 0.75;
          return (
            from: Offset(isLeft ? -0.03 : 1.03, 0.72 + random.nextDouble() * 0.1),
            speed: Offset((isLeft ? 1 : -1) * push, -(0.9 + random.nextDouble() * 0.9)),
            size: 7 + random.nextDouble() * 7,
            spin: (random.nextDouble() - 0.5) * 16,
            delay: random.nextDouble() * 0.12,
            color: colors[random.nextInt(colors.length)],
          );
        }(),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in _pieces) {
      final t = (time.value - p.delay) / (1 - p.delay);
      if (t <= 0 || t >= 1) continue;
      // Lực cản làm mảnh giấy chậm lại rồi đung đưa rơi xuống
      final glide = 1 - exp(-3.2 * t);
      final x = p.from.dx + p.speed.dx * glide * 0.72 + 0.02 * sin(t * 9 + p.spin);
      final y = p.from.dy + p.speed.dy * glide * 0.62 + 1.15 * t * t;
      canvas
        ..save()
        ..translate(x * size.width, y * size.height)
        ..rotate(p.spin * t)
        // Lật mặt như mảnh giấy thật
        ..scale(1, 0.35 + 0.65 * cos(p.spin * t * 1.7).abs());
      paint.color = p.color.withValues(alpha: t > 0.75 ? (1 - t) * 4 : 1);
      _shape(canvas, p.size, paint);
      canvas.restore();
    }
  }

  void _shape(Canvas canvas, double s, Paint paint) {
    switch (style) {
      case AppStyle.classic:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: s, height: s * 0.62), const Radius.circular(1.5)),
          paint,
        );
      case AppStyle.riverNight:
        canvas.drawPath(starPath(Offset.zero, s * 0.7), paint);
      case AppStyle.terrace || AppStyle.bay || AppStyle.oldTown:
        canvas.drawPath(petalPath(s * 1.3), paint);
    }
  }

  @override
  bool shouldRepaint(_RainPainter old) => false;
}

/// Cánh hoa hoặc chiếc lá nằm ngang, dài [length], tâm ở gốc toạ độ.
Path petalPath(double length) => Path()
  ..moveTo(-length / 2, 0)
  ..quadraticBezierTo(-length * 0.05, -length * 0.42, length / 2, 0)
  ..quadraticBezierTo(-length * 0.05, length * 0.42, -length / 2, 0)
  ..close();

/// Ngôi sao bốn cánh nhọn.
Path starPath(Offset c, double r) {
  final path = Path();
  for (var i = 0; i < 8; i++) {
    final a = pi * i / 4 - pi / 2;
    final p = c + Offset(cos(a), sin(a)) * (i.isEven ? r : r * 0.34);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// Dấu hoàn thành: vòng tròn chạy kín, dấu tích vẽ ra, rồi một vòng sáng lan đi.
class SuccessMark extends StatelessWidget {
  final double size;
  final Color color;

  const SuccessMark({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: context.reduceMotion ? 1 : 0, end: 1),
          duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 1100),
          builder: (_, t, __) => CustomPaint(painter: _SuccessPainter(t, color)),
        ),
      );
}

class _SuccessPainter extends CustomPainter {
  final double t;
  final Color color;

  const _SuccessPainter(this.t, this.color);

  double _part(double from, double to, Curve curve) => curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * 0.38;
    final ring = _part(0, 0.45, Curves.easeInOutCubic);
    final fill = _part(0.35, 0.6, Curves.easeOut);
    final tick = _part(0.45, 0.75, Curves.easeOutCubic);
    final wave = _part(0.5, 1, Curves.easeOut);
    if (wave > 0 && wave < 1) {
      canvas.drawCircle(
        c,
        r * (1 + 0.32 * wave),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 * (1 - wave) + 0.5
          ..color = color.withValues(alpha: 0.6 * (1 - wave)),
      );
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * 0.06
      ..color = color;
    canvas
      ..drawCircle(c, r, Paint()..color = color.withValues(alpha: 0.16 * fill))
      ..drawArc(Rect.fromCircle(center: c, radius: r), -pi / 2, 2 * pi * ring, false, stroke);
    if (tick > 0) {
      final path = Path()
        ..moveTo(c.dx - r * 0.42, c.dy + r * 0.04)
        ..lineTo(c.dx - r * 0.1, c.dy + r * 0.36)
        ..lineTo(c.dx + r * 0.46, c.dy - r * 0.3);
      final metric = path.computeMetrics().first;
      canvas.drawPath(metric.extractPath(0, metric.length * tick), stroke);
    }
  }

  @override
  bool shouldRepaint(_SuccessPainter old) => old.t != t || old.color != color;
}
