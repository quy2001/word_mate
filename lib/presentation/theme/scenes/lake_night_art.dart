import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:word_mate/presentation/theme/scenes/scene_art.dart';

/// Hồ núi về đêm, dùng dải màu nền của giao diện mặc định. Mỗi từ nhớ được là một
/// ngôi sao sáng lên.
class LakeNightArt extends SceneArt {
  const LakeNightArt();

  static const _shore = 206.0;
  static const _moon = Offset(268, 66);

  static const _stars = [
    Offset(54, 48), Offset(118, 30), Offset(176, 62), Offset(88, 92), Offset(214, 28), Offset(324, 38),
    Offset(28, 84), Offset(146, 98), Offset(340, 92), Offset(70, 22), Offset(206, 92), Offset(304, 108),
  ];

  static double _far(double x) => 142 - 26 * sin(x * 0.017 + 0.6) - 12 * sin(x * 0.041 + 1.9) - 4 * sin(x * 0.11);
  static double _mid(double x) => 170 - 20 * sin(x * 0.021 + 3.4) - 9 * sin(x * 0.052 + 0.4) - 3 * sin(x * 0.15 + 1);
  static double _near(double x) => 196 - 11 * sin(x * 0.018 + 5.1) - 5 * sin(x * 0.06 + 2.2);

  static Path _ridge(double Function(double x) top, double bottom) {
    final path = Path()..moveTo(scenePage.left, bottom);
    for (var x = scenePage.left; x <= scenePage.right; x += 4) {
      path.lineTo(x, top(x));
    }
    return path
      ..lineTo(scenePage.right, bottom)
      ..close();
  }

  @override
  void paintFar(Canvas canvas) {
    canvas.drawRect(scenePage, verticalGradient(scenePage, const [0xFF241743, 0xFF33305F, 0xFF3F5B7C, 0xFF4B7C8C]));
    // Bụi sao li ti, đứng yên
    final random = Random(7);
    for (var i = 0; i < 70; i++) {
      final at = Offset(random.nextDouble() * 400 - 12, random.nextDouble() * 118);
      canvas.drawCircle(at, 0.4 + random.nextDouble() * 0.5, fillPaint(0xFFE9E4FF, 0.2 + random.nextDouble() * 0.35));
    }
    drawGlow(canvas, _moon, 74, 0xFFF3E9D2, 0.26);
    canvas
      ..drawCircle(_moon, 17, fillPaint(0xFFF6EEDC))
      ..drawCircle(_moon + const Offset(-5, -3), 3.6, fillPaint(0xFFDCD0BE, 0.55))
      ..drawCircle(_moon + const Offset(5, 5), 2.6, fillPaint(0xFFDCD0BE, 0.5))
      ..drawCircle(_moon + const Offset(4, -7), 1.8, fillPaint(0xFFDCD0BE, 0.45));
    _slope(canvas, _far, 206, const [0xFF53668C, 0xFF5F8596], 0.5);
  }

  /// Dãy núi: thân chuyển màu xuống sương, sườn phía trăng hơi sáng.
  void _slope(Canvas canvas, double Function(double x) top, double bottom, List<int> colors, double light) {
    final path = _ridge(top, bottom);
    canvas
      ..drawPath(path, verticalGradient(Rect.fromLTRB(0, 108, 375, bottom), colors))
      ..save()
      ..clipPath(path);
    for (var x = -12.0; x < 395; x += 6.5) {
      // Nét khắc theo sườn núi
      final y = top(x);
      final reach = 16 + 12 * sin(x * 0.7).abs();
      canvas.drawLine(
        Offset(x, y),
        Offset(x - 5 - reach * 0.35, y + reach),
        strokePaint(0xFFDDE6F2, 0.8, 0.13 * light * (1 + sin(x * 0.05))),
      );
    }
    canvas.restore();
  }

  @override
  void paintMotion(Canvas canvas, double t) {
    // Dải sương nằm ngang trôi qua lại giữa hai dãy núi
    final drift = sin(2 * pi * t);
    for (final (x, y, w, alpha) in [(70.0, 166.0, 190.0, 0.2), (280.0, 158.0, 220.0, 0.16), (180.0, 180.0, 260.0, 0.14)]) {
      final at = Offset(x + 14 * drift * (x > 200 ? -1 : 1), y);
      final rect = Rect.fromCenter(center: at, width: w, height: 15);
      canvas.drawOval(
        rect,
        Paint()
          ..shader = Gradient.radial(
            Offset.zero,
            1,
            [const Color(0xFFD5E6EE).withValues(alpha: alpha), const Color(0x00D5E6EE)],
            null,
            TileMode.clamp,
            (Float64List(16)
              ..[0] = w / 2
              ..[5] = 7.5
              ..[10] = 1
              ..[12] = at.dx
              ..[13] = at.dy
              ..[15] = 1),
          ),
      );
    }
  }

  @override
  void paintNear(Canvas canvas) {
    _slope(canvas, _mid, _shore + 2, const [0xFF2F4468, 0xFF37627A], 0.8);
    final water = Rect.fromLTRB(scenePage.left, _shore, scenePage.right, scenePage.bottom);
    canvas.drawRect(water, verticalGradient(water, const [0xFF3E7186, 0xFF25506A, 0xFF1A3452]));
    // Bóng núi dưới nước
    canvas
      ..save()
      ..clipRect(water)
      ..translate(0, _shore * 2)
      ..scale(1, -1)
      ..drawPath(_ridge(_mid, _shore), fillPaint(0xFF1F3B58, 0.5))
      ..restore();
    canvas.drawPath(_ridge(_near, _shore + 3), verticalGradient(const Rect.fromLTRB(0, 180, 375, 210), const [0xFF1B2A48, 0xFF1A3850]));
    for (var x = -14.0; x < 392; x += 7) {
      final h = 11 + 8 * sin(x * 1.3).abs() + 5 * sin(x * 0.31).abs();
      // Chừa khoảng trống cho căn nhà
      if (x > 74 && x < 112) continue;
      _pine(canvas, Offset(x, _near(x) + 3), h);
    }
    _cabin(canvas, const Offset(92, 197));
  }

  void _pine(Canvas canvas, Offset root, double h) {
    final path = Path();
    for (var i = 0; i < 3; i++) {
      final top = root.dy - h * (1 - i * 0.24);
      final half = h * (0.15 + i * 0.07);
      path
        ..moveTo(root.dx, top)
        ..lineTo(root.dx + half, top + h * 0.42)
        ..lineTo(root.dx - half, top + h * 0.42)
        ..close();
    }
    canvas
      ..drawPath(path, fillPaint(0xFF14223C))
      ..drawLine(root + Offset(h * 0.03, -h * 0.9), root + Offset(h * 0.18, -h * 0.5), strokePaint(0xFF8FB1C4, 0.6, 0.4));
  }

  void _cabin(Canvas canvas, Offset at) {
    canvas
      ..drawRect(Rect.fromLTWH(at.dx - 11, at.dy - 9, 22, 12), fillPaint(0xFF2A2340))
      ..drawPath(
        Path()
          ..moveTo(at.dx - 15, at.dy - 8)
          ..lineTo(at.dx - 7, at.dy - 18)
          ..lineTo(at.dx + 8, at.dy - 18)
          ..lineTo(at.dx + 15, at.dy - 8)
          ..close(),
        fillPaint(0xFF191530),
      )
      ..drawLine(at + const Offset(-7, -18), at + const Offset(8, -18), strokePaint(0xFF9FB7CC, 0.8, 0.6));
    for (final dx in [-5.0, 4.0]) {
      canvas.drawRect(Rect.fromCenter(center: at + Offset(dx, -3), width: 4.4, height: 4.8), fillPaint(0xFFFFCF87));
    }
    drawGlow(canvas, at + const Offset(0, -3), 24, 0xFFFFC272, 0.32);
  }

  @override
  void paintOver(Canvas canvas, double t, int slots, double bloom) {
    final wave = 2 * pi * t;
    // Vệt trăng và ánh đèn nhà lung linh trên mặt hồ
    for (var i = 0; i < 22; i++) {
      final y = _shore + 4 + i * 3.9;
      final sway = sin(wave * 8 + i * 1.7);
      // Vệt sáng đứt quãng, càng gần càng rộng và nhạt
      final w = (3 + i * 0.75) * (0.55 + 0.45 * sin(i * 2.3 + wave * 5).abs());
      final x = _moon.dx + sway * (1 + i * 0.2) + 3 * sin(i * 4.1);
      canvas.drawLine(Offset(x - w, y), Offset(x + w, y), strokePaint(0xFFF3E9D2, 1.9, 0.46 - i * 0.018));
      if (i < 8) {
        canvas.drawLine(Offset(90 + sway, y), Offset(95 + sway, y), strokePaint(0xFFFFC272, 1.7, 0.45 - i * 0.05));
      }
    }
    for (var i = 0; i < slots; i++) {
      final open = SceneArt.openness(i, bloom);
      final at = spot(i);
      if (open == 0) {
        canvas.drawCircle(at, 1.1, fillPaint(0xFFE9E4FF, 0.45));
        continue;
      }
      final twinkle = 0.82 + 0.18 * sin(wave * (5 + i % 3) + i * 2.1);
      final r = 6.4 * SceneArt.pop(open) * (0.9 + 0.1 * twinkle);
      drawGlow(canvas, at, r * 2.3, 0xFFFFE3AE, 0.34 * open * twinkle);
      canvas.drawPath(_star(at, r), fillPaint(0xFFFFEFCB, 0.7 + 0.3 * twinkle));
    }
  }

  static Path _star(Offset c, double r) {
    final path = Path()..moveTo(c.dx, c.dy - r);
    for (var i = 1; i <= 4; i++) {
      final a = -pi / 2 + i * pi / 2;
      path.quadraticBezierTo(c.dx, c.dy, c.dx + cos(a) * r, c.dy + sin(a) * r);
    }
    return path..close();
  }

  @override
  void paintFront(Canvas canvas) {
    // Lau sậy sát ống kính
    for (final (x, h, lean) in [(-4.0, 66.0, 9.0), (8.0, 50.0, 13.0), (20.0, 36.0, 8.0), (378.0, 60.0, -10.0), (366.0, 42.0, -13.0)]) {
      final tip = Offset(x + lean, 312 - h);
      canvas
        ..drawPath(
          Path()
            ..moveTo(x, 322)
            ..quadraticBezierTo(x + lean * 0.2, 312 - h * 0.5, tip.dx, tip.dy),
          strokePaint(0xFF0F1B30, 1.8),
        )
        ..drawOval(Rect.fromCenter(center: tip, width: 4.2, height: 14), fillPaint(0xFF16243C));
    }
  }

  @override
  Offset spot(int i) => _stars[i % _stars.length];

  @override
  void paintTouch(Canvas canvas, Offset at, double age) {
    canvas.drawCircle(at, 4 + 22 * age, strokePaint(0xFFFFE3AE, 1.4 * (1 - age) + 0.2, 0.7 * (1 - age)));
  }
}
