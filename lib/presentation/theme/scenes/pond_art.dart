import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';

/// Buổi trưa: hồ sen có cá koi, mỗi từ đã học là một bông sen nở.
class PondArt extends SceneArt {
  const PondArt();

  static const _spots = [
    (Offset(128, 122), 23.0), (Offset(290, 92), 24.0), (Offset(60, 150), 24.0), (Offset(214, 128), 21.0),
    (Offset(318, 158), 22.0), (Offset(158, 178), 22.0), (Offset(96, 220), 24.0), (Offset(250, 196), 23.0),
    (Offset(330, 228), 21.0), (Offset(188, 238), 22.0), (Offset(214, 72), 17.0), (Offset(40, 206), 16.0),
  ];

  @override
  Offset spot(int i) => _spots[i].$1;

  @override
  void paintFar(Canvas canvas) {
    canvas.drawRect(scenePage, verticalGradient(scenePage, const [0xFF6FCBD2, 0xFFAEE8E2, 0xFF7ED0D4]));

    // Vùng nước sâu, viền tan dần
    for (final (x, y, w) in const [(262.0, 66.0, 118.0), (212.0, 112.0, 70.0), (40.0, 200.0, 92.0), (336.0, 226.0, 104.0), (140.0, 268.0, 88.0)]) {
      canvas
        ..save()
        ..translate(x, y)
        ..scale(1, 0.58);
      drawGlow(canvas, Offset.zero, w, 0xFF2F7FB8, 0.7);
      canvas.restore();
    }
    for (final (x, y, w) in const [(20.0, 116.0, 44.0), (345.0, 112.0, 46.0), (236.0, 262.0, 54.0)]) {
      canvas
        ..drawOval(Rect.fromCenter(center: Offset(x + 3, y + 5), width: w, height: w * 0.62), fillPaint(0xFF2F6F86, 0.25))
        ..drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: w * 0.62), fillPaint(0xFF8FA98F))
        ..drawOval(Rect.fromCenter(center: Offset(x - 3, y - 4), width: w * 0.6, height: w * 0.3), fillPaint(0xFFB8CBA6));
    }
  }

  @override
  void paintMotion(Canvas canvas, double t) {
    final wave = 2 * pi * t;

    // Vân sáng dưới đáy hồ, uốn lượn liên tục
    for (var row = 0; row < 9; row++) {
      final path = Path();
      for (var x = -10.0; x <= 390; x += 7) {
        final y = 18.0 + row * 34 + 9 * sin(x / 34 + wave * 3 + row * 1.7) + 5 * sin(x / 17 - wave * 5 + row);
        x < 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, strokePaint(0xFFFFFFFF, 2.2, 0.13 + 0.07 * sin(wave * 2 + row)));
    }

    // Gợn nước tự lan ở vài chỗ
    for (var i = 0; i < 5; i++) {
      final p = (t * 6 + i / 5) % 1;
      _ripple(canvas, Offset(46.0 + (i * 83) % 300, 66.0 + (i * 61) % 190), p, 30, 0.5);
    }

    const fish = [
      (Offset(176, 118), 34.0, 26.0, 1, 0.0, 0xFFFFFFFF, 0xFFE8603C),
      (Offset(248, 132), 40.0, 30.0, -1, 0.35, 0xFFF0552F, 0xFFFFFFFF),
      (Offset(128, 196), 48.0, 24.0, 1, 0.6, 0xFFF29A3A, 0xFFF7C26B),
      (Offset(276, 236), 44.0, 22.0, -1, 0.85, 0xFFFFFFFF, 0xFF2E3A4A),
    ];
    for (final (center, rx, ry, dir, phase, body, mark) in fish) {
      final a = 2 * pi * (t * 2 * dir + phase);
      final at = center + Offset(cos(a) * rx * 1.25, sin(a) * ry * 1.2);
      final heading = atan2(cos(a) * ry * dir, -sin(a) * rx * dir);
      _koi(canvas, at + const Offset(5, 8), heading, t, phase, 0xFF1F5C78, 0xFF1F5C78, 0.24);
      _koi(canvas, at, heading, t, phase, body, mark, 1);
    }
  }

  void _ripple(Canvas canvas, Offset at, double age, double reach, double alpha) {
    for (final delay in const [0.0, 0.22]) {
      final p = (age - delay) / (1 - delay);
      if (p <= 0 || p >= 1) continue;
      final r = reach * (1 - pow(1 - p, 2));
      canvas.drawOval(
        Rect.fromCenter(center: at, width: r * 2, height: r * 1.3),
        strokePaint(0xFFFFFFFF, 2.2 * (1 - p) + 0.4, alpha * (1 - p)),
      );
    }
  }

  @override
  void paintNear(Canvas canvas, int slots, double bloom) {
    // Lá và hoa ở mép hồ
    for (final (x, y, turn) in const [(-4.0, 130.0, 1.2), (-4.0, 262.0, 0.8), (379.0, 178.0, -1.1), (379.0, 276.0, -0.7), (-2.0, 60.0, 1.7), (377.0, 70.0, -1.8)]) {
      _fern(canvas, Offset(x, y), turn);
    }
    for (final (x, y, c) in const [(8.0, 244.0, 0xFFE46AA0), (20.0, 262.0, 0xFFF08DB8), (366.0, 206.0, 0xFFB88BDC), (358.0, 254.0, 0xFFE46AA0)]) {
      drawBlossom(canvas, Offset(x, y), 13, 6, fillPaint(c), fillPaint(0xFFFFE3A0), slim: 0.42);
    }
  }

  @override
  void paintOver(Canvas canvas, double t, int slots, double bloom) {
    final wave = 2 * pi * t;
    for (var i = 0; i < slots; i++) {
      final (at, r) = _spots[i];
      // Lá sen dập dềnh theo nước
      final drift = Offset(1.6 * sin(wave * 3 + i), 1.4 * cos(wave * 4 + i * 1.3));
      _lotus(canvas, at + drift, r, SceneArt.openness(i, bloom), i);
    }

    // Chuồn chuồn lượn qua rồi đậu lại
    final fly = Offset(196 + 92 * sin(wave), 62 + 26 * sin(wave * 2) + 1.5 * sin(wave * 30));
    canvas
      ..drawOval(Rect.fromCenter(center: fly + const Offset(6, 26), width: 22, height: 5), fillPaint(0xFF1F5C78, 0.16))
      ..save()
      ..translate(fly.dx, fly.dy)
      ..rotate(0.5 * cos(wave));
    final beat = 0.25 * sin(wave * 80);
    for (final side in const [-1.0, 1.0]) {
      for (final (back, len) in const [(0.25, 17.0), (-0.3, 15.0)]) {
        canvas
          ..save()
          ..rotate(side * (pi / 2 + back) + side * beat)
          ..drawOval(Rect.fromLTWH(-2.4, -len, 4.8, len), fillPaint(0xFFFFFFFF, 0.62))
          ..restore();
      }
    }
    canvas
      ..drawLine(const Offset(0, -4), const Offset(0, 15), strokePaint(0xFF2A7F8E, 2.4))
      ..drawCircle(const Offset(0, -6), 2.8, fillPaint(0xFFE4574A))
      ..restore();

    // Cánh sen rơi, xoay chậm theo gió
    for (var i = 0; i < 7; i++) {
      final p = (t * (2 + i % 2) + i * 0.171) % 1;
      canvas
        ..save()
        ..translate((i * 67 + 90 * p + 16 * sin(wave * 4 + i)) % 400 - 12, 320 * p - 14)
        ..rotate(wave * 3 + i)
        ..scale(1, 0.5 + 0.5 * sin(wave * 7 + i).abs())
        ..drawPath(petalPath(11), fillPaint(i.isEven ? 0xFFFFC9D8 : 0xFFFFF0F3, 0.9))
        ..restore();
    }
  }

  /// Nước gợn sóng và bắn giọt.
  @override
  void paintTouch(Canvas canvas, Offset at, double age) {
    _ripple(canvas, at, age, 62, 0.95);
    _ripple(canvas, at, (age - 0.15).clamp(0.0, 1.0), 40, 0.8);
    drawBurst(canvas, at, min(1, age * 1.7), count: 9, reach: 26, fall: 18, piece: (canvas, i, fade) {
      canvas.drawCircle(Offset.zero, i.isEven ? 2 : 1.3, fillPaint(0xFFFFFFFF, 0.9 * fade));
    });
  }

  void _fern(Canvas canvas, Offset root, double turn) {
    canvas
      ..save()
      ..translate(root.dx, root.dy)
      ..rotate(turn);
    canvas.drawLine(Offset.zero, const Offset(0, -46), strokePaint(0xFF2E7A56, 2));
    for (var i = 0; i < 6; i++) {
      final len = 17.0 - i * 2;
      for (final side in const [-1.0, 1.0]) {
        canvas
          ..save()
          ..translate(0, -8.0 - i * 7)
          ..rotate(side * 1.05)
          ..drawOval(Rect.fromLTWH(-3, -len, 6, len), fillPaint(i.isEven ? 0xFF3F9A67 : 0xFF57B07A))
          ..restore();
      }
    }
    canvas.restore();
  }

  void _lotus(Canvas canvas, Offset at, double r, double open, int i) {
    final pop = SceneArt.pop(open);
    final notch = 0.5 + i * 1.3;
    Path pad(Offset c) => Path()
      ..moveTo(c.dx, c.dy)
      ..arcTo(Rect.fromCircle(center: c, radius: r), notch, 2 * pi - 0.55, false)
      ..close();
    canvas
      ..drawPath(pad(at + const Offset(4, 6)), fillPaint(0xFF2B6E88, 0.28))
      ..drawPath(pad(at), Paint()..shader = Gradient.radial(at - Offset(r * 0.3, r * 0.3), r * 1.5, const [Color(0xFF6CC184), Color(0xFF3C8F5C)]))
      ..drawCircle(at, r * 0.72, strokePaint(0xFF7CC48C, 1, 0.6));
    for (var k = 0; k < 9; k++) {
      final a = notch + 0.35 + k * 0.62;
      if (a > notch + 2 * pi - 0.6) break;
      canvas.drawLine(at, at + Offset(cos(a), sin(a)) * r * 0.9, strokePaint(0xFF7CC48C, 1, 0.7));
    }
    if (open < 1) {
      canvas
        ..drawOval(Rect.fromCenter(center: at, width: 8, height: 12), fillPaint(0xFFF2A9C0))
        ..drawOval(Rect.fromCenter(center: at + const Offset(0, 1), width: 4, height: 9), fillPaint(0xFFFCE3EA));
    }
    if (open > 0) {
      drawGlow(canvas, at, r * 1.25 * pop, 0xFFFFF1F4, 0.55 * open);
      final outer = i % 3 == 1 ? 0xFFD9C6F2 : (i.isEven ? 0xFFFBD9DF : 0xFFFFE9D6);
      drawBlossom(canvas, at, r * 0.86 * pop, 10, fillPaint(outer), fillPaint(0xFFF5C862), slim: 0.26);
      drawBlossom(canvas, at, r * 0.58 * pop, 8, fillPaint(0xFFFFF8F4), fillPaint(0xFFF2B93F), turn: 0.3, slim: 0.28);
    }
  }

  void _koi(Canvas canvas, Offset at, double heading, double t, double phase, int body, int mark, double alpha) {
    final sway = 3 * sin(2 * pi * (t * 14 + phase));
    final skin = fillPaint(body, alpha);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(heading)
      ..drawPath(
        Path()
          ..moveTo(15, 0)
          ..cubicTo(10, -8, -4, -7, -14, sway * 0.4)
          ..lineTo(-23, sway - 5)
          ..quadraticBezierTo(-20, sway, -23, sway + 5)
          ..lineTo(-14, sway * 0.4)
          ..cubicTo(-4, 7, 10, 8, 15, 0)
          ..close(),
        skin,
      )
      ..drawOval(const Rect.fromLTWH(1, -10, 8, 5), skin)
      ..drawOval(const Rect.fromLTWH(1, 5, 8, 5), skin);
    if (alpha == 1) {
      canvas
        ..drawOval(const Rect.fromLTWH(4, -4, 8, 6), fillPaint(mark))
        ..drawOval(const Rect.fromLTWH(-9, -3, 9, 6), fillPaint(mark));
    }
    canvas.restore();
  }
}
