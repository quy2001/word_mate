import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';

/// Buổi tối: trời sao trên mặt hồ, mỗi từ đã học thắp sáng một ngôi sao.
class NightArt extends SceneArt {
  const NightArt();

  static const _moon = Offset(292, 84);
  static const _spots = [
    Offset(34, 136), Offset(66, 110), Offset(98, 128), Offset(126, 98), Offset(158, 116), Offset(186, 86),
    Offset(214, 108), Offset(234, 146), Offset(200, 160), Offset(164, 152), Offset(130, 166), Offset(84, 166),
  ];

  @override
  Offset spot(int i) => _spots[i];

  @override
  void paintFar(Canvas canvas) {
    canvas.drawRect(scenePage, verticalGradient(const Rect.fromLTWH(0, 0, 375, 215), const [0xFF090B24, 0xFF1B1848, 0xFF54408A]));
    // Dải ngân hà vắt chéo trời
    final random = Random(29);
    for (var i = 0; i < 9; i++) {
      drawGlow(canvas, Offset(-10 + i * 34.0, 132 - i * 15.0), 44 + random.nextDouble() * 16, i.isEven ? 0xFF7D6BD6 : 0xFF4F7FC9, 0.2);
    }
    for (var i = 0; i < 130; i++) {
      final along = random.nextDouble();
      final off = (random.nextDouble() + random.nextDouble() - 1) * 44;
      canvas.drawCircle(
        Offset(-10 + along * 290 + off * 0.4, 134 - along * 128 + off),
        0.3 + random.nextDouble() * 0.5,
        fillPaint(0xFFFFFFFF, 0.25 + random.nextDouble() * 0.45),
      );
    }
    drawGlow(canvas, _moon, 92, 0xFFFFF3D0, 0.42);
  }

  @override
  void paintMotion(Canvas canvas, double t) {
    final wave = 2 * pi * t;

    // Cực quang: ba dải lụa sáng uốn theo gió
    for (final (base, height, color, k) in const [(92.0, 74.0, 0xFF46E0B4, 0.0), (112.0, 60.0, 0xFF6FA8FF, 2.1), (78.0, 52.0, 0xFFB57BFF, 4.2)]) {
      double edge(double x) => base + 13 * sin(x / 52 + wave * 2 + k) + 7 * sin(x / 23 - wave * 3 + k);
      final glow = 0.34 + 0.12 * sin(wave * 3 + k);
      final clear = Color(color).withValues(alpha: 0);
      final points = <Offset>[], colors = <Color>[], order = <int>[];
      for (var x = -10.0; x <= 390; x += 10) {
        final low = edge(x), top = low - height * (0.75 + 0.25 * sin(x / 31 + wave * 4 + k));
        // Sáng nhất ở gần chân dải, tan dần lên trên; mỗi cột đậm nhạt khác nhau
        final shine = glow * (0.65 + 0.35 * sin(x / 13 + wave * 5 + k));
        final n = points.length;
        points.addAll([Offset(x, low + 14), Offset(x, low - 8), Offset(x, top)]);
        colors.addAll([clear, Color(color).withValues(alpha: shine), clear]);
        if (n > 0) {
          for (final row in const [0, 1]) {
            order.addAll([n - 3 + row, n - 2 + row, n + row, n - 2 + row, n + row, n + 1 + row]);
          }
        }
      }
      canvas.drawVertices(
        Vertices(VertexMode.triangles, points, colors: colors, indices: order),
        BlendMode.modulate,
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
    canvas
      ..drawCircle(_moon, 28, fillPaint(0xFFF6EFDC))
      ..drawCircle(_moon + const Offset(-9, -6), 6, fillPaint(0xFFDDD3C0))
      ..drawCircle(_moon + const Offset(8, 7), 8, fillPaint(0xFFDDD3C0))
      ..drawCircle(_moon + const Offset(10, -12), 3.5, fillPaint(0xFFDDD3C0));

    // Sao nền nhấp nháy
    final random = Random(11);
    for (var i = 0; i < 48; i++) {
      final p = Offset(random.nextDouble() * 375, random.nextDouble() * 168);
      final r = 0.6 + random.nextDouble() * 0.9;
      final speed = 5 + random.nextInt(9), phase = random.nextDouble();
      if ((p - _moon).distance < 34) continue;
      final shine = 0.5 + 0.5 * sin(2 * pi * (t * speed + phase));
      canvas.drawCircle(p, r, fillPaint(0xFFFFFFFF, 0.3 + 0.7 * shine));
      if (i % 8 == 0) canvas.drawPath(starPath(p, 2 + 3.5 * shine), fillPaint(0xFFFFFFFF, 0.8 * shine));
    }

    // Sao băng, ba lần mỗi vòng ở ba chỗ khác nhau
    for (final (at, x, y) in const [(0.12, 60.0, 26.0), (0.47, 170.0, 18.0), (0.81, 20.0, 70.0)]) {
      final p = (t - at) / 0.022;
      if (p > 0 && p < 1) _meteor(canvas, Offset(x + 120 * p, y + 46 * p), sin(pi * p));
    }
  }

  void _meteor(Canvas canvas, Offset head, double alpha) {
    final tail = head - const Offset(52, 20);
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = Gradient.linear(tail, head, [const Color(0x00FFFFFF), Color.fromRGBO(255, 255, 255, alpha)]),
    );
    drawGlow(canvas, head, 9, 0xFFFFFFFF, 0.9 * alpha);
  }

  @override
  void paintNear(Canvas canvas, int slots, double bloom) {
    // Núi, hồ và bờ
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, 200)
          ..lineTo(48, 172)
          ..lineTo(96, 200)
          ..lineTo(150, 178)
          ..lineTo(214, 206)
          ..lineTo(282, 170)
          ..lineTo(375, 204)
          ..lineTo(375, 300)
          ..lineTo(0, 300)
          ..close(),
        verticalGradient(const Rect.fromLTWH(0, 170, 375, 40), const [0xFF3B3270, 0xFF282150]),
      )
      ..drawRect(const Rect.fromLTWH(0, 208, 375, 92), verticalGradient(const Rect.fromLTWH(0, 208, 375, 70), const [0xFF3C3372, 0xFF1D1A45]));
    canvas.drawPath(
      Path()
        ..moveTo(0, 220)
        ..cubicTo(60, 212, 130, 232, 190, 250)
        ..cubicTo(250, 262, 320, 252, 375, 244)
        ..lineTo(375, 300)
        ..lineTo(0, 300)
        ..close(),
      fillPaint(0xFF15122F),
    );
    for (final (x, b, h) in const [(12.0, 226.0, 50.0), (34.0, 224.0, 38.0), (128.0, 236.0, 36.0), (150.0, 242.0, 46.0), (348.0, 254.0, 52.0), (368.0, 252.0, 40.0)]) {
      drawPine(canvas, x, b, h, 0xFF1D193F);
    }
    drawHouse(canvas, 62, 226, night: true);
  }

  @override
  void paintOver(Canvas canvas, double t, int slots, double bloom) {
    final wave = 2 * pi * t;

    // Trăng loang trên mặt hồ
    for (var i = 0; i < 6; i++) {
      final y = 213.0 + i * 5.5;
      final w = (48 - i * 5) * (0.75 + 0.25 * sin(wave * 9 + i * 1.8));
      final x = _moon.dx + 3 * sin(wave * 6 + i);
      canvas.drawLine(Offset(x - w / 2, y), Offset(x + w / 2, y), strokePaint(0xFFF6EFDC, 2, 0.26 + 0.2 * sin(wave * 9 + i * 1.8)));
    }

    // Chòm sao: đoạn nối tới sao đã sáng thì sáng theo
    for (var i = 1; i < slots; i++) {
      final open = SceneArt.openness(i, bloom);
      canvas.drawLine(_spots[i - 1], _spots[i], strokePaint(0xFFCFCBFF, 1, 0.16));
      if (open > 0) {
        canvas.drawLine(_spots[i - 1], Offset.lerp(_spots[i - 1], _spots[i], open)!, strokePaint(0xFFFFEFC4, 1.3, 0.75));
      }
    }
    for (var i = 0; i < slots; i++) {
      final open = SceneArt.openness(i, bloom);
      if (open < 1) canvas.drawCircle(_spots[i], 3, strokePaint(0xFFCFCBFF, 1.2, 0.6 * (1 - open)));
      if (open > 0) {
        final shine = 1 + 0.14 * sin(wave * 10 + i * 1.7);
        final size = 8.5 * SceneArt.pop(open);
        drawGlow(canvas, _spots[i], 19 * open * shine, 0xFFFFE29A, 0.6);
        canvas
          ..drawPath(starPath(_spots[i], size * shine), fillPaint(0xFFFFE08A))
          ..drawCircle(_spots[i], size * 0.24, fillPaint(0xFFFFFFFF));
      }
    }

    // Đèn trong nhà lay động, khói bếp
    drawGlow(canvas, const Offset(75, 211), 25 + 2 * sin(wave * 23), 0xFFFFC76B, 0.42 + 0.06 * sin(wave * 37));
    for (var i = 0; i < 4; i++) {
      final p = (t * 5 + i / 4) % 1;
      canvas.drawCircle(Offset(101 + 14 * p + 2 * sin(wave * 5 + i), 177 - 32 * p), 2.5 + 6 * p, fillPaint(0xFFB9B0E6, 0.26 * (1 - p)));
    }

    // Đom đóm
    for (var i = 0; i < 13; i++) {
      final at = Offset(
        (i * 73) % 375 + 18 * sin(wave * (1 + i % 3) + i),
        238 + (i * 17) % 44 + 10 * cos(wave * (2 + i % 2) + i * 2),
      );
      final shine = max(0.0, sin(wave * (6 + i % 5) + i * 2.3));
      drawGlow(canvas, at, 9, 0xFFE9FF9B, 0.75 * shine);
      canvas.drawCircle(at, 1.2, fillPaint(0xFFF8FFD6, shine));
    }
  }

  /// Bụi sao toả ra và một vệt sao băng.
  @override
  void paintTouch(Canvas canvas, Offset at, double age) {
    drawGlow(canvas, at, 46 * (0.4 + age), 0xFFFFE9A8, 0.7 * (1 - age));
    drawBurst(canvas, at, age, count: 12, reach: 48, fall: 10, piece: (canvas, i, fade) {
      canvas.drawPath(starPath(Offset.zero, i.isEven ? 5 : 3), fillPaint(i % 3 == 0 ? 0xFFC3B7FF : 0xFFFFF0B8, fade));
    });
    if (age < 0.5) _meteor(canvas, at + Offset(200 * age, 78 * age), sin(pi * age * 2));
  }
}
