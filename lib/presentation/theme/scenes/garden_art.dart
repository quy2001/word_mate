import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';

/// Buổi sáng: đồi cỏ bên hồ, mỗi từ đã học là một bông hoa nở.
class GardenArt extends SceneArt {
  const GardenArt();

  static const _spots = [
    Offset(286, 212), Offset(96, 214), Offset(172, 222), Offset(38, 200), Offset(232, 236), Offset(336, 226),
    Offset(134, 246), Offset(62, 240), Offset(200, 254), Offset(262, 256), Offset(312, 254), Offset(20, 250),
  ];
  static const _petals = [0xFF8E92CF, 0xFFE58A9B, 0xFFF3B65A, 0xFFD977A6, 0xFFFFF1D6, 0xFFE9785F];

  static const _sun = Offset(252, 74);

  @override
  Offset spot(int i) => _spots[i] - const Offset(0, 30);

  @override
  void paintFar(Canvas canvas) {
    canvas.drawRect(scenePage, verticalGradient(const Rect.fromLTWH(0, 0, 375, 190), const [0xFFEFCFBC, 0xFFF9DFB2, 0xFFFBEBCB]));
    drawGlow(canvas, _sun, 170, 0xFFFFE9A6, 0.75);

    // Hai dãy đồi xa, dãy sau nhạt hơn vì sương
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, 96)
          ..cubicTo(50, 70, 96, 84, 140, 92)
          ..cubicTo(200, 100, 240, 74, 300, 84)
          ..cubicTo(330, 90, 352, 80, 375, 76)
          ..lineTo(375, 200)
          ..lineTo(0, 200)
          ..close(),
        fillPaint(0xFFC7CDB8, 0.75),
      )
      ..drawPath(
        Path()
          ..moveTo(0, 108)
          ..cubicTo(60, 86, 110, 112, 160, 102)
          ..cubicTo(230, 88, 270, 130, 375, 122)
          ..lineTo(375, 200)
          ..lineTo(0, 200)
          ..close(),
        verticalGradient(const Rect.fromLTWH(0, 86, 375, 60), const [0xFF9DB8A6, 0xFFBACBB8]),
      )
      ..drawRect(
        const Rect.fromLTWH(60, 132, 260, 70),
        verticalGradient(const Rect.fromLTWH(60, 132, 260, 60), const [0xFFF8E3C4, 0xFFBFD5D6]),
      );
  }

  @override
  void paintMotion(Canvas canvas, double t) {
    final wave = 2 * pi * t;

    // Tia nắng xoay chậm và thở nhẹ
    final beam = Paint()
      ..shader = Gradient.radial(_sun, 260, [
        const Color(0xFFFFF6D6).withValues(alpha: 0.5 + 0.12 * sin(wave * 4)),
        const Color(0x00FFF6D6),
      ]);
    for (var i = 0; i < 12; i++) {
      // Tia rộng và hẹp xen kẽ, nên phải xoay chẵn hai tia mới khớp vòng lặp
      final a = 2 * pi * (i + 2 * t) / 12;
      final half = i.isEven ? 0.085 : 0.05;
      canvas.drawPath(
        Path()
          ..moveTo(_sun.dx, _sun.dy)
          ..lineTo(_sun.dx + cos(a - half) * 260, _sun.dy + sin(a - half) * 260)
          ..lineTo(_sun.dx + cos(a + half) * 260, _sun.dy + sin(a + half) * 260)
          ..close(),
        beam,
      );
    }
    drawGlow(canvas, _sun, 58 + 3 * sin(wave * 4), 0xFFFFF0B8, 0.95);
    canvas.drawCircle(_sun, 28, verticalGradient(Rect.fromCircle(center: _sun, radius: 28), const [0xFFFFE993, 0xFFF6CB5C]));

    // Mây trôi ngang màn hình, mỗi đám một tốc độ
    for (final (start, y, w, laps, a) in const [(0.12, 58.0, 62.0, 1, 0.8), (0.62, 40.0, 50.0, 1, 0.75), (0.36, 80.0, 34.0, 2, 0.5)]) {
      final x = ((start + t * laps) % 1) * 495 - 60;
      drawCloud(canvas, Offset(x, y + 2 * sin(wave * 2 + y)), w, fillPaint(0xFFFFFFFF, a));
    }

    // Mặt hồ lấp lánh
    for (var i = 0; i < 12; i++) {
      final glint = sin(wave * (6 + i % 4) + i * 1.9);
      if (glint <= 0) continue;
      final x = 128.0 + (i * 47) % 116, y = 142.0 + (i * 13) % 38;
      canvas.drawLine(Offset(x, y), Offset(x + 6 + 12 * glint, y), strokePaint(0xFFFFFFFF, 1.4, 0.8 * glint));
    }

    // Thuyền buồm và bóng dưới nước
    final boat = Offset(170 + 22 * sin(wave), 158 + 1.2 * sin(wave * 6));
    canvas
      ..drawOval(Rect.fromCenter(center: boat + const Offset(1, 12), width: 28, height: 5), fillPaint(0xFF7E9C9E, 0.35))
      ..save()
      ..translate(boat.dx, boat.dy)
      ..rotate(0.05 * sin(wave * 5))
      ..drawPath(
        Path()
          ..moveTo(-12, 0)
          ..lineTo(14, 0)
          ..lineTo(9, 7)
          ..lineTo(-8, 7)
          ..close(),
        fillPaint(0xFFB4604C),
      )
      ..drawPath(
        Path()
          ..moveTo(0, -2)
          ..lineTo(0, -26)
          ..quadraticBezierTo(12 + 2 * sin(wave * 5), -14, 13, -2)
          ..close(),
        fillPaint(0xFFFFFAEC),
      )
      ..drawPath(
        Path()
          ..moveTo(-2, -2)
          ..lineTo(-2, -20)
          ..quadraticBezierTo(-9, -10, -10, -2)
          ..close(),
        fillPaint(0xFFF3D9C0),
      )
      ..restore();

    // Đàn chim bay ngang trời hai lượt mỗi vòng
    final flight = (t * 2 + 0.15) % 1;
    for (final (dx, dy) in const [(0.0, 0.0), (-14.0, -7.0), (-15.0, 8.0), (-29.0, -13.0), (-31.0, 14.0)]) {
      final o = Offset(flight * 480 - 40 + dx, 66 - 26 * sin(pi * flight) + dy);
      final flap = 3.4 * sin(wave * 48 + dx);
      canvas.drawPath(
        Path()
          ..moveTo(o.dx - 6, o.dy - flap)
          ..quadraticBezierTo(o.dx - 2.5, o.dy - flap * 0.6 - 1, o.dx, o.dy)
          ..quadraticBezierTo(o.dx + 2.5, o.dy - flap * 0.6 - 1, o.dx + 6, o.dy - flap),
        strokePaint(0xFF6D6A5C, 1.4, 0.85),
      );
    }
  }

  @override
  void paintNear(Canvas canvas, int slots, double bloom) {
    // Hai bờ hồ
    canvas.drawPath(
      Path()
        ..moveTo(0, 126)
        ..cubicTo(60, 126, 90, 142, 112, 166)
        ..cubicTo(140, 192, 220, 192, 248, 168)
        ..cubicTo(276, 142, 320, 128, 375, 128)
        ..lineTo(375, 300)
        ..lineTo(0, 300)
        ..close(),
      verticalGradient(const Rect.fromLTWH(0, 126, 375, 90), const [0xFFA9C99A, 0xFF82AD84]),
    );
    for (final (x, b, h) in const [(14.0, 146.0, 48.0), (38.0, 150.0, 38.0), (58.0, 148.0, 52.0), (84.0, 156.0, 40.0), (266.0, 160.0, 34.0), (352.0, 146.0, 50.0), (370.0, 150.0, 40.0)]) {
      drawPine(canvas, x, b, h, 0xFF6FA078);
    }
    drawHouse(canvas, 286, 162, night: false);

    // Đồi gần
    canvas.drawPath(
      Path()
        ..moveTo(0, 196)
        ..cubicTo(80, 178, 150, 214, 230, 214)
        ..cubicTo(290, 214, 330, 200, 375, 206)
        ..lineTo(375, 300)
        ..lineTo(0, 300)
        ..close(),
      verticalGradient(const Rect.fromLTWH(0, 190, 375, 110), const [0xFF6C9A62, 0xFF466F49]),
    );
  }

  @override
  void paintOver(Canvas canvas, double t, int slots, double bloom) {
    final wave = 2 * pi * t;

    // Khói bếp
    for (var i = 0; i < 4; i++) {
      final p = (t * 5 + i / 4) % 1;
      canvas.drawCircle(
        Offset(325 + 12 * p + 3 * sin(wave * 5 + i), 113 - 34 * p),
        3 + 6 * p,
        fillPaint(0xFFFFFFFF, 0.42 * (1 - p)),
      );
    }

    // Cỏ và hoa ngả theo từng đợt gió lướt từ trái sang phải
    double wind(double x) => 0.09 * sin(wave * 6 - x / 55) + 0.04 * sin(wave * 11 - x / 23);
    final grass = Path();
    final random = Random(7);
    for (var i = 0; i < 60; i++) {
      final p = Offset(random.nextDouble() * 375, 216 + random.nextDouble() * 76);
      final lean = wind(p.dx) * 26;
      for (final (dx, h) in const [(-2.5, 7.0), (0.5, 10.0), (3.5, 6.0)]) {
        grass
          ..moveTo(p.dx, p.dy)
          ..quadraticBezierTo(p.dx + dx * 0.4, p.dy - h * 0.6, p.dx + dx + lean, p.dy - h);
      }
    }
    canvas.drawPath(grass, strokePaint(0xFF9BC088, 1.3, 0.75));
    for (var i = 0; i < slots; i++) {
      _flower(canvas, _spots[i], SceneArt.openness(i, bloom), _petals[i % _petals.length], wind(_spots[i].dx));
    }

    // Bướm bay hình số tám
    for (final (x, y, c, k) in const [(112.0, 186.0, 0xFFF0A95B, 0.0), (262.0, 182.0, 0xFFFFF4DC, 2.0), (190.0, 200.0, 0xFFB9A6E8, 4.0)]) {
      final o = Offset(x + 34 * sin(wave * 2 + k), y + 13 * sin(wave * 4 + k));
      final w = 1.2 + 4.2 * sin(wave * 40 + k).abs();
      canvas
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.4 * cos(wave * 2 + k))
        ..drawOval(Rect.fromLTWH(-w, -5, w, 6), fillPaint(c))
        ..drawOval(Rect.fromLTWH(0, -5, w, 6), fillPaint(c))
        ..drawOval(Rect.fromLTWH(-w * 0.75, 0, w * 0.75, 4), fillPaint(c, 0.8))
        ..drawOval(Rect.fromLTWH(0, 0, w * 0.75, 4), fillPaint(c, 0.8))
        ..drawLine(const Offset(0, -4), const Offset(0, 4), strokePaint(0xFF4D4636, 1))
        ..restore();
    }

    // Phấn hoa bay lên trong nắng
    for (var i = 0; i < 16; i++) {
      final p = (t * (2 + i % 3) + i * 0.137) % 1;
      drawGlow(
        canvas,
        Offset((i * 61) % 375 + 14 * sin(wave * 3 + i), 280 - 150 * p),
        3.4,
        0xFFFFF6C9,
        0.9 * sin(pi * p),
      );
    }
  }

  /// Cánh hoa tung lên.
  @override
  void paintTouch(Canvas canvas, Offset at, double age) {
    drawGlow(canvas, at, 34 * (0.5 + age), 0xFFFFF3C4, 0.6 * (1 - age));
    drawBurst(canvas, at, age, count: 11, reach: 46, fall: 34, piece: (canvas, i, fade) {
      canvas.drawPath(petalPath(9), fillPaint(_petals[i % _petals.length], fade));
    });
  }

  void _flower(Canvas canvas, Offset root, double open, int color, double sway) {
    final pop = SceneArt.pop(open);
    final h = 18 + 12 * pop;
    canvas
      ..drawOval(Rect.fromCenter(center: root + const Offset(3, 1), width: 16, height: 4), fillPaint(0xFF2F4F30, 0.28))
      ..save()
      ..translate(root.dx, root.dy)
      ..rotate(sway)
      ..translate(-root.dx, -root.dy);
    final head = root - Offset(0, h);
    final leaf = fillPaint(0xFF7FB07A);
    canvas.drawLine(root, head, strokePaint(0xFF3F6A43, 2));
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..save()
        ..translate(root.dx, root.dy - h * 0.35)
        ..rotate(side * 0.95)
        ..drawOval(Rect.fromCenter(center: const Offset(0, -6), width: 5, height: 12), leaf)
        ..restore();
    }
    // Nụ
    if (open < 1) {
      canvas
        ..drawOval(Rect.fromCenter(center: head, width: 7, height: 11), fillPaint(color))
        ..drawOval(Rect.fromCenter(center: head + const Offset(0, 3), width: 8, height: 7), leaf);
    }
    if (open > 0) {
      drawBlossom(canvas, head, 13 * pop, 8, fillPaint(color), fillPaint(0xFFF4C95D));
      drawBlossom(canvas, head, 8 * pop, 8, fillPaint(0xFFFFFFFF, 0.35), fillPaint(0xFFFFE08A), turn: 0.4);
    }
    canvas.restore();
  }
}
